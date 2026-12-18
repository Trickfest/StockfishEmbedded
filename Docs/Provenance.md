# Provenance

StockfishEmbedded vendors an exact source snapshot from
[official Stockfish](https://github.com/official-stockfish/Stockfish) under
`ThirdParty/Stockfish`. Version 1.18.0 pins this upstream commit:

```text
84eda064146c63fa3b75464ad423d6bffce4d659
```

## Source identity

Clones include the snapshot directly; there is no engine submodule to fetch.
The repository originated with `git subtree --squash`. Later updates may use an
exported upstream tree so a candidate can be tested before committing. In that
case older `git-subtree-split` metadata is not the current source identity.
These updates retain reviewable vendored snapshots, not the complete upstream
commit history. Compare actual trees before reporting upstream lag.

The upstream tree ID is `03371d0668ee17876dec19756cc7844d11470938`.
The [upstream comparison](https://github.com/official-stockfish/Stockfish/compare/feb944e2d7a5549e46a7fa741422e2729b4be706...84eda064146c63fa3b75464ad423d6bffce4d659)
covers the 24 commits since the snapshot in 1.17.1.

Upstream Stockfish files are unmodified. The embedded adaptation, stream
transport, external-network preflight, and lifecycle handling live outside
that tree, principally in `Sources/SFEngine`.

Both build systems compile [StockfishOptions.cpp](../Sources/SFEngine/StockfishOptions.cpp)
in place of upstream [ucioption.cpp](../ThirdParty/Stockfish/src/ucioption.cpp).
This GPL-licensed adaptation retains the original notice. Its only code
change is in `OptionsMap::setoption`, which keeps whitespace inside paths.
The [update process](UpdatingStockfish.md#refresh-and-reconcile) checks for
drift at each refresh.

## Network identity

The default SFNNv20 network is `nn-f12a5c2e781c.nnue` (138,360,528 bytes).
Its SHA-256 digest is:

```text
f12a5c2e781cc2a11751a2773ecf4be9eb5e83b0c6512e03df6b971bda76c982
```

The file is an ignored local asset, not a package resource. The download helper
verifies the hash prefix encoded in its filename; the full local gate also
checks the documented full digest against the file. The 1.17.x network,
`nn-6abd563d6cfa.nnue`, has the same SFNNv20 layout and different weights.
SFNNv18 (`nn-c9e480e92425.nnue`), SFNNv17 (`nn-252f33942263.nnue`), and older
PSQT-layout networks are incompatible with this snapshot.
See [the upstream network update](https://github.com/official-stockfish/Stockfish/pull/7426)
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
