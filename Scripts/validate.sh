#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$REPO_ROOT"
Scripts/download-nnue.sh

# SwiftPM and Xcode build the path-aware version of this translation unit.
# Require a fresh review of the parser on upstream changes, and disallow
# unrelated differences elsewhere in the file.
options_source=ThirdParty/Stockfish/src/ucioption.cpp
options_adapter=Sources/SFEngine/StockfishOptions.cpp
if [[ "$(shasum -a 256 "$options_source" | awk '{print $1}')" != \
      2db44584cb35c6e7602f143d48683d8c8a3840abd7d795cb09f016e34e2c36d9 ]] ||
  ! diff -u <(sed '/^void OptionsMap::setoption(/,/^}/d' "$options_source") \
            <(sed '1,/^\/\/ Only OptionsMap::setoption differs\./d; /^void OptionsMap::setoption(/,/^}/d' "$options_adapter"); then
  printf 'Reconcile %s with %s as described in Docs/UpdatingStockfish.md.\n' \
    "$options_adapter" "$options_source" >&2
  exit 1
fi

# A sandbox denial would also produce "Local memory" at runtime. Reject the
# Unix directory probe in the product itself, even on hosts that deny access.
check_local_network() {
  local product="$1" symbols
  [[ -s "$product" ]] || { echo "Missing engine product: $product" >&2; return 1; }
  symbols="$(nm -u "$product")"
  if grep -Eq '(^|[[:space:]])_lstat(\$.*)?$' <<< "$symbols" ||
    LC_ALL=C grep -aFq '/tmp/stockfish-' "$product"; then
    echo "Unexpected Stockfish temporary-directory access: $product" >&2
    return 1
  fi
  echo "Verified local NNUE storage: $product"
}

NNUE_FILE="$(sed -nE 's/^#define[[:space:]]+EvalFileDefaultName[[:space:]]+"([^"]+)".*/\1/p' \
  ThirdParty/Stockfish/src/evaluate.h | head -n 1)"
NNUE_PATH="Resources/NNUE/$NNUE_FILE"
for documentation_file in README.md AGENTS.md Resources/NNUE/README.md; do
  if ! grep -Fq "$NNUE_FILE" "$documentation_file"; then
    echo "$documentation_file does not name the current NNUE file: $NNUE_FILE" >&2
    exit 1
  fi
done

NNUE_SHA256="$(shasum -a 256 "$NNUE_PATH" | awk '{print $1}')"
for public_documentation_file in README.md Resources/NNUE/README.md; do
  if ! grep -Fq "$NNUE_SHA256" "$public_documentation_file"; then
    echo "$public_documentation_file does not contain the current NNUE SHA-256: $NNUE_SHA256" >&2
    exit 1
  fi
done

swift package dump-package >/dev/null
swift build
swift test
swift build -c release
swift test -c release
swift test --sanitize=thread

SIMULATOR_SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
swift build \
  --triple arm64-apple-ios26.0-simulator \
  --sdk "$SIMULATOR_SDK"

CLEAN_PACKAGE_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/stockfishembedded-clean-package.XXXXXX")"
cleanup() {
  rm -rf "$CLEAN_PACKAGE_ROOT"
}
trap cleanup EXIT

rsync -a \
  --exclude .build \
  --exclude .git \
  --exclude .swiftpm \
  --exclude build \
  --exclude 'Resources/NNUE/*.nnue' \
  "$REPO_ROOT/" "$CLEAN_PACKAGE_ROOT/"

(
  cd "$CLEAN_PACKAGE_ROOT"
  swift package dump-package >/dev/null
  swift build
  swift test
)

# Exercise the exact source-only shared scheme SPI uses, without relying on
# an ignored local NNUE file or the legacy embedded-network library targets.
for destination in 'platform=macOS,arch=arm64' 'generic/platform=iOS'; do
  xcodebuild \
    -project "$CLEAN_PACKAGE_ROOT/StockfishEmbedded.xcodeproj" \
    -scheme StockfishEmbedded \
    -configuration Release \
    -destination "$destination" \
    -derivedDataPath "$CLEAN_PACKAGE_ROOT/.build/xcode-spi" \
    ARCHS=arm64 \
    CODE_SIGNING_ALLOWED=NO \
    build
done

for config in Release Release-iphoneos; do
  check_local_network "$CLEAN_PACKAGE_ROOT/.build/xcode-spi/Build/Products/$config/SFEngine.o"
done

xcodebuild \
  -project StockfishEmbedded.xcodeproj \
  -scheme SFEngine-macOS \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath build \
  build

xcodebuild \
  -project StockfishEmbedded.xcodeproj \
  -scheme SFEngineCLITestObjC \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath build \
  build
./build/Build/Products/Debug/SFEngineCLITestObjC

xcodebuild \
  -project StockfishEmbedded.xcodeproj \
  -scheme SFEngineCLITestSwift \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath build \
  build
./build/Build/Products/Debug/SFEngineCLITestSwift

xcodebuild \
  -project StockfishEmbedded.xcodeproj \
  -scheme SFEngineCLISoakTestSwift \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath build \
  build
./build/Build/Products/Debug/SFEngineCLISoakTestSwift --iterations 5 --movetime 500

xcodebuild \
  -project StockfishEmbedded.xcodeproj \
  -scheme SFEngineTests \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath build \
  test

xcodebuild \
  -project StockfishEmbedded.xcodeproj \
  -scheme SFEngineTestSwiftUI \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  build

xcodebuild \
  -project StockfishEmbedded.xcodeproj \
  -scheme SFEngine-iOS \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  build

check_local_network build/Build/Products/Debug/libSFEngine-macOS.a
check_local_network build/Build/Products/Release-iphoneos/libSFEngine-iOS.a

for license in LICENSE ThirdParty/Stockfish/Copying.txt; do
  if [[ ! -s "$license" ]]; then
    echo "Current worktree is missing a required nonempty license: $license" >&2
    exit 1
  fi
done

# archive-source packages committed HEAD, not a dirty validation candidate.
# Always check worktree notices; check the distributable archive when clean.
if [[ -z "$(git status --porcelain)" ]]; then
  source_archive="$REPO_ROOT/.build/StockfishEmbedded-source.zip"
  rm -f "$source_archive"
  swift package archive-source --output "$source_archive"
  archive_root="$(basename "$source_archive" .zip)"
  for license in LICENSE ThirdParty/Stockfish/Copying.txt; do
    if ! unzip -Z1 "$source_archive" | grep -Fx "$archive_root/$license" >/dev/null; then
      echo "Source archive is missing required license: $license" >&2
      exit 1
    fi
  done
else
  echo "Skipping committed-source archive check for a dirty worktree; current license files are present."
fi

echo "StockfishEmbedded validation succeeded"
