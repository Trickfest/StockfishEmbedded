# Provenance

StockfishEmbedded vendors an exact source snapshot from
[official Stockfish](https://github.com/official-stockfish/Stockfish) under
`ThirdParty/Stockfish`. Version 1.16.0 pins this upstream commit:

```text
cc5e425ce9a2ef7b19b7a57d5394b4f5779c5a72
```

## Source identity

Clones include the snapshot directly; there is no engine submodule to fetch.
The repository originated with `git subtree --squash`. Later updates may use an
exported upstream tree so a candidate can be tested before committing. In that
case older `git-subtree-split` metadata is not the current source identity.
These updates retain reviewable vendored snapshots, not the complete upstream
commit history. Compare actual trees before reporting upstream lag.

The upstream tree ID is `83382a4cde1f41cb41f8f0fb81f8587cf7d114ea`.
The [upstream comparison](https://github.com/official-stockfish/Stockfish/compare/1e7e6bdeb97669a950b8e4c063770d135f54f55b...cc5e425ce9a2ef7b19b7a57d5394b4f5779c5a72)
covers the 46 commits since the snapshot in 1.15.0.

Upstream Stockfish files are unmodified. The embedded adaptation, stream
transport, external-network preflight, and lifecycle handling live outside
that tree, principally in `Sources/SFEngine`.

## Network identity

The default SFNNv20 network is `nn-684d0e60e71d.nnue` (138,360,528 bytes).
Its SHA-256 digest is:

```text
684d0e60e71dc6a995cc5026fa623d46b96ae52931894609e981914cf3dd3d94
```

The file is an ignored local asset, not a package resource. The download helper
verifies the hash prefix encoded in its filename; the full local gate also
checks the documented full digest against the file. The 1.15.0 network,
`nn-68752b755c93.nnue`, has the same SFNNv20 layout and different weights.
SFNNv18 (`nn-c9e480e92425.nnue`), SFNNv17 (`nn-252f33942263.nnue`), and older
PSQT-layout networks are incompatible with this snapshot.
See [the upstream network update](https://github.com/official-stockfish/Stockfish/pull/7353)
and [network setup](../Resources/NNUE/README.md).

## Test fixtures and notices

The default soak files are attributed to Stockfish's GPL benchmark positions
in [Resources/Soak/README.md](../Resources/Soak/README.md). Preserve attribution
when reusing them; do not copy GPL test code/corpora into a permissive package
for superficial test parity.

Keep the root [GPL license](../LICENSE), upstream
[Copying.txt](../ThirdParty/Stockfish/Copying.txt), and upstream attribution.
For the existing distribution notice, see [Licensing](../README.md#licensing).
Do not prune vendored notices or documentation while reorganizing wrapper docs.
