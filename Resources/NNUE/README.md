# NNUE Files

NNUE stands for *Efficiently Updatable Neural Network*. Stockfish uses this
roughly 138 MB (132 MiB) data file to evaluate chess positions. It is required
for engine searches, but it is not source code or an executable.

This repository does not track the `.nnue` file, and the Swift package does not
download it. From a repository clone, run:

```
Scripts/download-nnue.sh
```

The current default is `nn-684d0e60e71d.nnue`. The script reads that name
from Stockfish's `EvalFileDefaultName`, downloads the matching network from the
official Stockfish test server into this directory, and verifies that its
SHA-256 digest begins with the hash encoded in the filename. Existing files are
verified before reuse; pass `--force` to download a fresh copy.

The complete expected SHA-256 value for the current file is:

```text
684d0e60e71dc6a995cc5026fa623d46b96ae52931894609e981914cf3dd3d94
```

File size: 138,360,528 bytes.

The `SFEngine` Swift package itself builds without this file. Runtime package
clients supply a local network URL with
`SFEngine(networkFileURL:lineHandler:)`; they may bundle this downloaded file or
manage a verified copy in app-owned storage. See the main README's
**Quick start with Swift Package Manager** section for the Xcode resource and
Swift initialization steps.

Update the app's resource reference and network together whenever the default
filename changes. Versions 1.15.0 and 1.16.0 both use SFNNv20. The new file
contains the weights tuned for 1.16.0, and the two files have different
checksums. Startup preflight checks format compatibility for an explicit
local URL. The download helper checks that you have the exact default file.
Older layouts such as SFNNv18 (`nn-c9e480e92425.nnue`), SFNNv17
(`nn-252f33942263.nnue`), and the PSQT layout (`nn-134a887f4c8f.nnue`) are
incompatible. Keep older local files while a consumer still references them.

If you need to download it manually from the repository root:

```
mkdir -p Resources/NNUE
curl --proto '=https' --tlsv1.2 --location --fail --show-error \
  https://tests.stockfishchess.org/api/nn/nn-684d0e60e71d.nnue \
  --output Resources/NNUE/nn-684d0e60e71d.nnue
shasum -a 256 Resources/NNUE/nn-684d0e60e71d.nnue
```
