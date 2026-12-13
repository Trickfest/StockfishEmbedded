# Provenance

StockfishEmbedded vendors an exact source snapshot from
[official Stockfish](https://github.com/official-stockfish/Stockfish) under
`ThirdParty/Stockfish`. Versions 1.17.0 and 1.17.1 pin this upstream commit:

```text
feb944e2d7a5549e46a7fa741422e2729b4be706
```

## Source identity

Clones include the snapshot directly; there is no engine submodule to fetch.
The repository originated with `git subtree --squash`. Later updates may use an
exported upstream tree so a candidate can be tested before committing. In that
case older `git-subtree-split` metadata is not the current source identity.
These updates retain reviewable vendored snapshots, not the complete upstream
commit history. Compare actual trees before reporting upstream lag.

The upstream tree ID is `e1dcda52640113d42c6d08bff5c5caa2f967df21`.
The [upstream comparison](https://github.com/official-stockfish/Stockfish/compare/cc5e425ce9a2ef7b19b7a57d5394b4f5779c5a72...feb944e2d7a5549e46a7fa741422e2729b4be706)
covers the 20 commits since the snapshot in 1.16.0.

Upstream Stockfish files are unmodified. The embedded adaptation, stream
transport, external-network preflight, and lifecycle handling live outside
that tree, principally in `Sources/SFEngine`.

## Network identity

The default SFNNv20 network is `nn-6abd563d6cfa.nnue` (138,360,528 bytes).
Its SHA-256 digest is:

```text
6abd563d6cfaffd0d648c21bfd0417a90984907ea824c45cf21da6d211a708df
```

The file is an ignored local asset, not a package resource. The download helper
verifies the hash prefix encoded in its filename; the full local gate also
checks the documented full digest against the file. The 1.16.0 network,
`nn-684d0e60e71d.nnue`, has the same SFNNv20 layout and different weights.
SFNNv18 (`nn-c9e480e92425.nnue`), SFNNv17 (`nn-252f33942263.nnue`), and older
PSQT-layout networks are incompatible with this snapshot.
See [the upstream network update](https://github.com/official-stockfish/Stockfish/pull/7396)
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
