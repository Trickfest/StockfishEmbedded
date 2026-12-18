# AGENTS.md

This repo embeds the Stockfish chess engine as an in-process static library for iOS and macOS,
wrapped by a small Objective-C API (`SFEngine`) that is safe to call from Swift.

## Layout
- `Package.swift` – SwiftPM source-library foundation for the `SFEngine`
  product.
- `.spi.yml` – Swift Package Index build and DocC configurations for supported
  package platforms.
- The shared `StockfishEmbedded` Xcode scheme builds the local Swift package
  product for SPI's iOS checks without an NNUE asset. Legacy `SFEngine-iOS`
  and `SFEngine-macOS` targets retain their embedded-network behavior.
- `StockfishEmbedded.xcodeproj` – Xcode project and build targets.
- `Sources/` – adapter layer, CLI smoke tests, and soak runner.
- `Sources/SFEngine/SFEngine.docc/` – Swift package documentation landing page.
- `IOSSwiftUI/` – SwiftUI smoke test app (iOS/iPadOS).
- `ThirdParty/Stockfish/` – vendored Stockfish sources.
- `Resources/NNUE/` – NNUE network files (download required).
- `Resources/Soak/` – default soak test positions.
- `Docs/` – public architecture, examples, testing, troubleshooting, provenance,
  and upstream-update guides. Keep README and DocC quick starts in sync.

## Required assets
NNUE weights are not in Git. Download the required net before building:
```
Scripts/download-nnue.sh
```
The script verifies the SHA-256 prefix encoded in the Stockfish network
filename before accepting a cached or downloaded file.

The SwiftPM target is the exception: it defines `NNUE_EMBEDDING_OFF`, so
`swift package dump-package`, `swift build`, and the package import test must
work from a clean checkout without the ignored network file. Runtime callers
must create `SFEngine` with `initWithNetworkFileURL:lineHandler:` and keep that
local file available until the engine stops. The wrapper preflights it with
Stockfish's own parser before entering the UCI loop, preventing an invalid
network from reaching Stockfish's process-terminating verification path.

`swift test` runs external-network contract/search cases when the ignored local
file is present and skips only asset-dependent cases in a clean checkout. Missing
configuration and incompatible-network behavior remain covered without the
asset. Do not add the network as a SwiftPM resource or build-time download.

## Updating vendored Stockfish

The public maintainer procedure is in `Docs/UpdatingStockfish.md`; source and
network identity are recorded in `Docs/Provenance.md`. Keep those guides in
sync with the current snapshot when doing an authorized upstream refresh.
Stockfish is vendored in `ThirdParty/Stockfish` with `git subtree --squash`.
Keep upstream Stockfish sources unmodified; make repo-specific integration changes
only in this repo's wrapper/build files.

1. Ensure the official upstream remote exists and is fresh:
```
git remote get-url stockfish
git fetch stockfish master
git log -1 --oneline stockfish/master
```
If the `stockfish` remote is missing, add it first:
```
git remote add stockfish https://github.com/official-stockfish/Stockfish.git
git fetch stockfish master
```

2. Check the actual vendored tree before treating subtree metadata as current:
```
git log --grep='git-subtree-dir: ThirdParty/Stockfish' --pretty=format:'%B' -n 1
git diff --quiet 'stockfish/master^{tree}' HEAD:ThirdParty/Stockfish && echo "vendored tree matches stockfish/master"
git diff --stat 'stockfish/master^{tree}' HEAD:ThirdParty/Stockfish
git rev-list --count <git-subtree-split>..stockfish/master
```
If the tree comparison succeeds, the vendored source is 0 commits behind
`stockfish/master` even if the last `git-subtree-split` line points at an older
upstream commit. Use the `git-subtree-split` count as metadata freshness only
after checking the actual tree; it can be stale when a vendoring update was
committed manually instead of through `git subtree pull`.

3. Pull the latest official Stockfish `master` into the vendored subtree:
```
git subtree pull --prefix ThirdParty/Stockfish stockfish master --squash
```

This command creates commits. When the user requires an uncommitted validation
candidate, export the pinned upstream tree and copy it into `ThirdParty/Stockfish`
instead. Record the SHA in the README and eventual update commit, and verify
the exact vendored tree against that upstream revision before publication.

4. Audit the embedded UCI shim against upstream `main.cpp`:
```
git show stockfish/master:src/main.cpp
```
Compare Stockfish's initialization sequence with
`Sources/SFEngine/EmbeddedUCI.cpp`. Port any new or removed setup steps while
preserving the repo-specific stream redirection, fake `argv`, and embedded
entry point. This shim intentionally mimics Stockfish `main()` before calling
`UCIEngine::loop()`.

Compare the path-aware copy in `Sources/SFEngine/StockfishOptions.cpp` with
upstream `src/ucioption.cpp`. Follow `Docs/UpdatingStockfish.md` to carry the
file-path change forward and refresh the validation digest when needed.

5. Check whether Stockfish changed its required NNUE files:
```
rg -n 'EvalFileDefaultName|nn-[a-f0-9]+\.nnue' ThirdParty/Stockfish/src
```
The current vendored snapshot is `84eda064146c63fa3b75464ad423d6bffce4d659`
and defaults to `nn-f12a5c2e781c.nnue` (SFNNv20).
Download any new required nets into `Resources/NNUE/`,
delete obsolete local `.nnue` files that are no longer referenced by the
current Stockfish snapshot, and update this file, `README.md`, and
`Resources/NNUE/README.md` if the filenames changed. NNUE files are ignored
local assets and should not be committed.
Delay removal of an old local network while a sibling consumer still references
it; update that consumer first during the integration/release pass.

6. Refresh versioning documentation for the new snapshot:
```
git log --grep='git-subtree-dir: ThirdParty/Stockfish' --pretty=format:'%B' -n 1
rg -n '<old-subtree-split>|sf_[0-9]|Stockfish [0-9]|snapshot|Current vendored upstream commit' README.md Resources/NNUE/README.md
```
Replace `<old-subtree-split>` with the split recorded before the subtree pull.
Update `README.md`'s "Maintenance and provenance" section and
`Docs/Provenance.md` so `Current vendored upstream commit` matches the pinned
upstream SHA (or new `git-subtree-split`
line when using a subtree pull). Also check nearby
versioning examples and release/snapshot wording so they do not keep pointing
at the previous pre-update snapshot or an obsolete release tag. Historical
`CHANGELOG.md` entries should keep the SHAs from their original releases; update
only the new/current changelog entry if you add one for the Stockfish update.

7. Build and run smoke tests after the subtree and shim updates:
```
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngine-macOS -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngineCLITestObjC -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build
./build/Build/Products/Debug/SFEngineCLITestObjC
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngineCLITestSwift -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build
./build/Build/Products/Debug/SFEngineCLITestSwift
```

8. Run a short soak test when smoke tests pass:
```
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngineCLISoakTestSwift -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build
./build/Build/Products/Debug/SFEngineCLISoakTestSwift --iterations 5 --movetime 500
```

## Build (Xcode)
1. Open `StockfishEmbedded.xcodeproj`.
2. Build `SFEngine-iOS` or `SFEngine-macOS` for static libs.
3. Run `SFEngineCLITestObjC` or `SFEngineCLITestSwift` for smoke tests.
4. Run `SFEngineTestSwiftUI` for the iOS/iPadOS smoke app. Generic device
   builds of the app require a Development Team unless code signing is disabled
   for build-only validation.

## Build (SwiftPM foundation)
```
swift package dump-package
swift build
swift test
```

These commands must not download or require an NNUE file. The package is
Apple-arm64-only and uses explicit NEON compilation settings. Runtime searches
through the SwiftPM product require
`SFEngine(networkFileURL:lineHandler:)` with a caller-owned local network file.

## Build (CLI)
```
# macOS static lib (Debug)
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngine-macOS -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build

# iOS static lib (Release)
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngine-iOS -configuration Release -destination 'generic/platform=iOS' -derivedDataPath build

# macOS CLI smoke test (ObjC)
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngineCLITestObjC -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build
./build/Build/Products/Debug/SFEngineCLITestObjC

# macOS CLI smoke test (Swift)
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngineCLITestSwift -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build
./build/Build/Products/Debug/SFEngineCLITestSwift

# iOS/iPadOS SwiftUI smoke test (unsigned build only)
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngineTestSwiftUI -configuration Debug -destination 'generic/platform=iOS' -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
```

Run the complete non-interactive local gate with:
```
Scripts/validate.sh
```

## GitHub-hosted validation

StockfishEmbedded intentionally has no root GitHub Actions workflow. The
required NNUE network is not stored in Git, and the complete validation gate is
run locally with `Scripts/validate.sh`. A manually dispatched hosted workflow
may be added later with an explicit NNUE download and integrity check, but it is
currently deferred.

Do not add automatic `push`, `pull_request`, or scheduled validation triggers.
Until a manual workflow is intentionally introduced, neither the presence nor
successful completion of a GitHub Actions run is a completion, merge, or
release criterion. Local validation remains the expected evidence for relevant
changes.

## Soak tests (CLI)
```
xcodebuild -project StockfishEmbedded.xcodeproj -scheme SFEngineCLISoakTestSwift -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath build
./build/Build/Products/Debug/SFEngineCLISoakTestSwift --iterations 5 --movetime 500
```

## Notes
- Stockfish sources are vendored via `git subtree` and kept unmodified.
- `SFEngine` is intended for one start and one terminal stop per instance, with
  optional suspend/resume cycles between completed searches. Suspension joins
  the UCI-loop thread and releases the stream redirect while retaining the
  loaded engine and NNUE network.
- Only one `SFEngine` may be active per process because the embedded shim
  redirects process-wide C++ standard streams; a concurrent start is rejected.
- A suspended instance retains the wrapper's single-engine ownership lease;
  resume that instance rather than starting a second `SFEngine`.
- Line callbacks arrive in order on a wrapper-owned serial background queue.
- `stop` is terminal even before `start`; callback-initiated stop suppresses
  callbacks that were still queued behind the calling handler.
- Treat `sendCommand` input as trusted/generated UCI. The wrapper rejects
  multiline, NUL-containing, oversized, and `Debug Log File` commands.
- SwiftPM builds also reject raw `EvalFile` changes. External NNUE selection is
  fixed at initialization so every search uses the preflighted caller-owned
  file.
- Keep standardized GPL source headers on this repo's owned wrapper, smoke-test,
  and test sources. Do not rewrite or normalize headers inside
  `ThirdParty/Stockfish`; those files belong to upstream Stockfish.
- The SwiftPM target spans the repository to compile vendored source. Keep its
  private-header exclusions in `Package.swift` so DocC extracts only the
  public Objective-C `SFEngine` API; validate symbol extraction and the DocC
  catalog when changing the public header or source layout.

## License
GPL-3.0. Using the static library in a distributed app generally requires the entire app
to be GPL-3.0 and source-available. See `LICENSE` for details.
