# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.18.0] - 2026-12-18

### Fixed

- Preserve repeated spaces and tabs in local NNUE and Syzygy paths. An app
  can now load a network from a folder with consecutive spaces. Tablebase
  discovery uses the full directory name even if a shorter spelling exists.
  Network URLs with line breaks are still rejected.

### Changed

- Refresh Stockfish to `84eda064146c63fa3b75464ad423d6bffce4d659`, 24 commits
  after the 1.17.1 snapshot. This includes a Syzygy hash lookup correction,
  endgame search improvements, and an evaluation fix for positions in check.
- Use `nn-f12a5c2e781c.nnue` (138,360,528 bytes) as the default SFNNv20
  network. Run `Scripts/download-nnue.sh` and update the app’s bundled file
  when upgrading. The Swift and Objective-C APIs are unchanged.

## [1.17.1] - 2026-12-13

### Fixed

- Keep NNUE replicas in process-local memory in SwiftPM and the legacy Apple
  libraries. Loading a network no longer probes a shared temporary directory
  or starts a Unix socket server. The Stockfish snapshot, network, and public
  Swift and Objective-C APIs are unchanged from 1.17.0.

## [1.17.0] - 2026-12-09

### Changed

- Refresh vendored Stockfish to `feb944e2d7a5549e46a7fa741422e2729b4be706`,
  20 commits after the previous snapshot. The update improves NNUE
  accumulation, preserves a principal variation on an immediate stop, and
  corrects MultiPV sorting for decisive tablebase lines.
- Update the default SFNNv20 network to `nn-6abd563d6cfa.nnue`
  (138,360,528 bytes). Download the matching network and update the app
  resource reference when upgrading. The Swift and Objective-C APIs are
  unchanged.

## [1.16.0] - 2026-11-29

### Changed

- Refresh vendored Stockfish to `cc5e425ce9a2ef7b19b7a57d5394b4f5779c5a72`,
  46 commits after the previous snapshot. The update includes search tuning,
  smaller sliding-attack tables, MultiPV time-management corrections, and
  stopping active searches before applying UCI option changes.
- Adopt `nn-684d0e60e71d.nnue` (138,360,528 bytes) as the default. This updates
  the SFNNv20 weights. Update app resources to use the new default filename.
- Remove the shim's `Attacks::init()` call to match upstream's compile-time
  attack table initialization. The Swift and Objective-C APIs are unchanged.
- Update the default-network regression assertion, setup examples, network
  provenance, and migration guidance for the new snapshot.

## [1.15.0] - 2026-11-14

### Changed

- Refresh unmodified upstream Stockfish to `1e7e6bdeb97669a950b8e4c063770d135f54f55b`,
  forty commits after the previous snapshot. Include search/NNUE optimizations,
  exact repetition verification, Skill Level PV output correction and bounds
  checking for malformed Syzygy symbol tables.
- Adopt SFNNv20 and matching `nn-68752b755c93.nnue` (138,360,528 bytes).
  Consumers must replace the preceding SFNNv18 network along with engine code.
- Replace the retired `k32q2.cpp` feature source with `k32h3.cpp` in SwiftPM
  and both legacy Xcode targets. Remove the package shim's `Position::init()`
  call to match upstream's compile-time initialization, and extend startup-parity
  checks to recognize `Attacks::init()`.
- Add the preceding SFNNv18 network to optional incompatible-network regression
  fixtures. Keep downloaded model weights out of source distributions.

## [1.14.0] - 2026-10-20

### Changed

- Refresh vendored Stockfish to `effdc3fd3f6de6e75fe1374a51a7a7eed66f880b`,
  fourteen upstream commits after the previous snapshot, including legal-only
  move generation, mate-finding/search improvements, and NNUE optimizations.
- Adopt upstream's SFNNv18 architecture and matching `nn-c9e480e92425.nnue`
  network. Replace app-bundled or app-managed networks when upgrading; the
  preceding `nn-252f33942263.nnue` layout is incompatible. Network files remain
  ignored local assets, not Swift package resources.
- Replace the retired `half_ka_v2_hm.cpp` feature source with `k32q2.cpp` in
  SwiftPM and both legacy Xcode library targets. The upstream startup sequence
  and external-network loader API are unchanged, so the embedded shim and
  public wrapper API do not need changes.

### Tests

- Check rejection of the preceding network as well as the older PSQT network
  whenever those optional migration fixtures are available locally.
- Expand external-network SwiftPM lifecycle, readiness, ownership/retry,
  callback-safe shutdown, failed-startup recovery, and terminal-position checks.
- Add matching independently authored position fixtures for both embedded
  engines; retain engine-specific no-move tokens and existing regression corpora.
- Strengthen soak invalid-input, cancellation, concurrent-run, completion-order,
  and timeout terminal-barrier checks using the existing runner.
- Add Thread Sanitizer package tests and clean committed-source notice checks
  to the local validation gate. These test-infrastructure additions do not
  change the production wrapper or public APIs.

### Documentation

- Align README and DocC organization with ArasanEmbedded, make readiness-gated
  search examples explicit, and add focused architecture, examples, testing,
  troubleshooting, provenance, and upstream-update guides. These documentation
  changes do not alter APIs or runtime behavior.

## [1.13.0] - 2026-10-09

### Changed

- Refresh vendored Stockfish to `49ea5ded38315cff8e67f4a677a9e7811612fbf6`,
  seven upstream commits after the previous snapshot, including search tuning,
  capture handling improvements, and removal of the NNUE PSQT accumulator.
- Require the matching `nn-252f33942263.nnue` network. Update app-bundled or
  app-managed copies when upgrading; the previous network layout is incompatible.
  Network files remain ignored local assets, not Swift package resources.
- Audit the embedded initialization and external-network preflight against
  upstream: the entry sequence and loader API are unchanged, so no native shim
  changes are needed.

### Added

- Expand package validation to exercise depth-8 searches and rejection of the
  previous network when available, alongside suspend/resume coverage.
- Validate optimized package builds/tests and clean, network-free SPI Xcode
  schemes for macOS and iOS, plus the legacy iOS Release library.

## [1.12.1] - 2026-10-05

### Added

- Added Swift Package Index badges and a DocC landing page with public API
  documentation, including external NNUE setup and engine lifecycle guidance.

### Fixed

- Added a shared `StockfishEmbedded` Xcode scheme for SPI's iOS build. It
  builds the local Swift package product without requiring the ignored NNUE
  asset, while leaving legacy embedded-network targets unchanged.

## [1.12.0] - 2026-09-29

### Added

- Added a root Swift Package Manager manifest exposing the existing `SFEngine`
  Objective-C API as a source library for iOS/iPadOS and macOS.
- Added Swift Package Index build configuration for the supported iOS and
  Apple-silicon macOS package schemes.
- Added a package-level Swift import test that constructs and stops an engine
  without requiring the ignored NNUE asset.
- Added `SFEngine(networkFileURL:lineHandler:)` and
  `SFEngine.defaultNetworkFileName` so SwiftPM clients can supply a bundled or
  downloaded NNUE network without making it a package resource.
- Added package runtime coverage for missing configuration, incompatible
  networks, an end-to-end search with the locally downloaded official net, and
  preserving that loaded network across a suspend/resume cycle.
- Added `suspend()` and `resume()` so a client that serializes multiple
  in-process engines can temporarily release Stockfish's process-wide stream
  ownership without reconstructing the engine or reparsing its NNUE network.

### Changed

- Compile the SwiftPM target with `NNUE_EMBEDDING_OFF` so manifest validation
  and clean-clone package builds do not download or embed the large network.
  Runtime clients now provide a local network URL, while the existing Xcode
  targets continue to embed the local NNUE file.
- Preflight caller-provided networks with Stockfish's own loader before entering
  the UCI loop, and reserve the raw `EvalFile` option for the wrapper-managed
  path in SwiftPM builds.
- Reworked the README around a newcomer-focused SwiftPM quick start that
  explains NNUE, provides verified download details, shows app-resource setup,
  and distinguishes the preferred package path from legacy Xcode integration.
- Extended the local validation gate to check the documented NNUE filename and
  full digest and to build and test a temporary clean package copy without the
  ignored network asset.
- Keep one Stockfish UCI engine alive across suspended UCI-loop threads, while
  retaining terminal `stop()` semantics and the one-`SFEngine`-per-process
  ownership rule.

### Fixed

- Make the SwiftUI smoke app's nested shutdown closures consistently capture
  the model weakly, resolving the Swift 6.4 ownership warning.
- Keep the SwiftPM build warning-free without modifying vendored Stockfish by
  compiling its evaluation implementation through a narrowly scoped diagnostic
  shim.

## [1.11.0] - 2026-09-28

### Changed

- Updated vendored Stockfish to upstream commit
  `0a215d6c9e48856ef630013b8ab8312941a59057` (official `master` as of
  2026-09-28), incorporating 22 subsequent commits after the `v1.10.0`
  snapshot, including search and evaluation tuning, a deep-recursion fix,
  performance work, and Apple/universal-build maintenance.
- Updated NNUE instructions to use `nn-134a887f4c8f.nnue`.
- Adopted Xcode 27 recommended project settings while keeping upstream
  Stockfish sources warning-suppressed and limiting `-Wno-comma` to the
  wrapper translation unit that includes Stockfish headers.
- Audited the embedded UCI shim against upstream `main.cpp`; no shim code
  changes were required for this Stockfish snapshot.

## [1.10.0] - 2026-09-12

### Changed

- Updated vendored Stockfish to upstream commit
  `59aae690f91d6f69aac194f447d84b4a2c3be778` (official `master` as of
  2026-09-12), incorporating Stockfish 19 and twelve subsequent `master`
  commits.
- Updated NNUE instructions to use `nn-1a298aa575a0.nnue`.
- Audited the embedded UCI shim against upstream `main.cpp`; no shim code
  changes were required for this Stockfish snapshot.

## [1.9.0] - 2026-08-06

### Changed

- Updated vendored Stockfish to upstream commit
  `762dd1da9a5db458180b2c5db6c53dc40ec61e1a` (official `master` as of
  2026-08-06).
- Updated Stockfish's embedded source list for the SFNNv16 architecture and
  added its new `pp_3wide.cpp` feature implementation to both library targets.
- Updated NNUE instructions to use `nn-ab28990d4ea3.nnue`.
- Audited the embedded UCI shim against upstream `main.cpp` and removed the
  retired `Bitboards::init()` startup step.

## [1.8.0] - 2026-07-13

### Added

- Added lifecycle, concurrent-instance, callback-stop/drain, unsafe-command,
  timeout-attribution, and soak runner regression coverage.
- Added `Scripts/validate.sh` as a single complete local validation entry point.
- Began tracking the Swift package lockfile for reproducible ArgumentParser
  resolution.

### Changed

- Updated vendored Stockfish to upstream commit
  `9a8dd81dd7f98cbf02f16c59b4377d174d6eb4b5` (official `master` as of
  2026-07-13).
- Updated NNUE instructions to use `nn-0ee0657fb25e.nnue`.
- Audited the embedded UCI shim against upstream `main.cpp` and adopted
  Stockfish's new `CommandLine` handoff into `UCIEngine`.
- Deliver engine output in order on a wrapper-owned serial callback queue and
  make callback-initiated shutdown safe; Swift now imports the handler as
  `@Sendable` so its cross-thread capture contract is compiler-visible.
- Make `stop` a terminal instance transition even when called before `start`,
  eliminating an ambiguous concurrent start/stop window.
- Enforce one active `SFEngine` per process because the upstream UCI loop uses
  process-wide C++ streams; rejected concurrent starts now report an
  `info string StockfishEmbedded error` line and may be retried later.
- Move the owned Swift smoke, soak, and test targets to Swift 6.
- Make Swift Debug builds explicitly unoptimized and testable instead of
  inheriting release-style compiler defaults from the sparse project settings.
- Align Release engine libraries with Stockfish's normal optimized build policy
  by using `-O3` and `NDEBUG`; Debug builds continue to retain assertions.
- Make the soak runner validate configuration/position input, preserve callback
  order, expose only the parsed best-move token, reject concurrent runs, and
  observe stop requests promptly during handshakes and delays.
- Verify the SHA-256 prefix encoded in NNUE filenames for cached and downloaded
  networks.
- Clarify the OS 26 deployment floor, required `-lc++` consumer setting,
  process-global stream boundary, trusted-command boundary, and GPL
  release checklist.
- Document that GitHub-hosted validation is intentionally deferred while the
  NNUE-backed local validation gate remains the expected release evidence.

### Fixed

- Break the engine thread's unintended retain of its `SFEngine` owner so
  releasing a running wrapper reaches deterministic shutdown instead of
  leaking or potentially attempting a fatal self-join.
- Serialize lifecycle state so concurrent `start`, `sendCommand`, and `stop`
  calls cannot race the thread handle or a closed command queue.
- Reject embedded NULs, multiple UCI lines, oversized commands, and Stockfish's
  incompatible process-static `Debug Log File` option at the owned boundary.
- Clear callback-less output buffers and protect line assembly from concurrent
  writers.
- Normalize C++ stream formatting/locale for UCI and restore the host's prior
  formatting, locale, tie, buffers, and safely restorable stream state.
- Stop the soak runner after an unrecovered timeout instead of allowing a late
  best move to be attributed to the next position; align emitted error events
  with summary error counts.
- Preserve a line consumed exactly at a timeout boundary instead of discarding
  a terminal `bestmove`, and suppress queued callbacks after handler-initiated
  shutdown returns.
- Return failure from the Objective-C and Swift CLI smoke tests unless `uciok`,
  `readyok`, and a legal best move are observed.
- Prevent the SwiftUI smoke app from starting a new engine until asynchronous
  teardown completes, and ignore output from stale run tokens.

### Removed

- Removed the unsafe soak `--continue-on-timeout` option and the corresponding
  `Configuration.stopOnTimeoutFailure` property. Recovered timeouts now consume
  that search's terminal `bestmove`; unrecovered timeouts always stop the run.
- Removed the XCFramework integration path from the current documentation;
  StockfishEmbedded is supported as source through its Xcode project rather
  than as a published binary package.

## [1.7.0] - 2026-07-02

### Changed

- Documented `SFEngine` threading, Stockfish search workers, and the difference
  between UCI search limits, app-side timeouts, and cooperative `stop` requests.
- Updated vendored Stockfish subtree to upstream commit
  `6088838797d6333711c17fe2c0962fa0858517ec` (official `master` as of
  2026-07-02).
- Updated NNUE instructions to use `nn-af1339a6dea3.nnue`.
- Audited the embedded UCI shim against upstream `main.cpp`; no shim code
  changes were required for this Stockfish snapshot.

## [1.6.2] - 2026-06-29

### Fixed

- Detach `std::cin` from `std::cout` while Stockfish runs against
  wrapper-provided streams, avoiding flushes against redirected output during
  engine shutdown and restart.
- Join the engine thread during shutdown instead of detaching it after a timeout,
  so redirected stream buffers outlive the running UCI loop.

### Tests

- Added repeated stop/search lifecycle coverage for active searches and fresh
  engine starts.

## [1.6.1] - 2026-06-22

### Added

- Added `Scripts/download-nnue.sh` to download the NNUE file required by the
  current vendored Stockfish snapshot.

### Changed

- Updated NNUE setup docs to use the helper script as the primary setup path.

## [1.6.0] - 2026-06-21

### Changed
- Updated vendored Stockfish subtree to upstream commit
  `74a0a73715322608332038f7c0151ddf0609a59a` (official `master` as of
  2026-06-21).
- Updated NNUE instructions to use `nn-71d6d32cb962.nnue`.
- Audited the embedded UCI shim against upstream `main.cpp`; no shim code
  changes were required for this Stockfish snapshot.

## [1.5.1] - 2026-06-21

### Changed
- Added a README reference to `SwiftChessDemo` showing how
  `StockfishEmbedded` combines with `SwiftChessTools` in a realistic iOS chess
  app.
- Clarified the unsigned command-line build path for the iOS/iPadOS SwiftUI
  smoke app when a Development Team is not configured.
- Standardized GPL source headers across owned wrapper, smoke-test, and test
  sources while leaving vendored Stockfish files untouched.

## [1.5.0] - 2026-05-26
### Added
- Added an `EmbeddedUCI` parity regression test that compares the wrapper startup lifecycle against the vendored Stockfish `main.cpp` path.

### Changed
- Updated vendored Stockfish subtree to upstream commit `77a8f6ccf31846d63452f79e143fbc6dc62ae3a8` (official `master` as of 2026-05-25).
- Updated NNUE instructions to use `nn-83a0d6daf7e5.nnue`.
- Updated the embedded UCI shim to mirror Stockfish's new `Attacks::init()` startup step.
- Clarified the vendored Stockfish update instructions to compare the actual `ThirdParty/Stockfish` tree against upstream before using subtree metadata to report how far the vendored source is behind.

## [1.4.0] - 2026-05-04
### Changed
- Updated vendored Stockfish subtree to upstream commit `5095cd16c97e7596f2d2a02eb05ed8e030af991f` (official `master` as of 2026-05-04).
- Updated NNUE instructions to use `nn-fcf986aea78a.nnue`.
- Updated the embedded UCI shim to mirror Stockfish `main.cpp` more closely.
- Added documented steps for future vendored Stockfish updates.

## [1.3.0] - 2026-04-30
### Changed
- Updated vendored Stockfish subtree to upstream commit `1a882efc7fc22b3b16893a406e6060916022fcc4` (official `master` as of 2026-04-30).
- Updated NNUE instructions to use `nn-f68ec79f0fe3.nnue` (big net) and `nn-47fc8b7fff06.nnue` (small net).
- Clarified README wording around the engine worker thread.

## [1.2.0] - 2026-03-11
### Added
- Added `SFEngineTests` XCTest harness with baseline coverage for wrapper contracts, perft node counts, tactical checks, and score-band assertions.
- Expanded `SFEngineTests` coverage with additional contract checks, perft positions, score-band cases, and a larger data-driven tactical mate-in-one regression set.

### Changed
- Refactored the `SFEngineTests` harness and tests to async/await, replacing semaphore-based waits and cursor polling with an async line mailbox and async XCTest expectations.
- Shared CLI Xcode schemes for `SFEngineCLITestObjC`, `SFEngineCLITestSwift`, and `SFEngineCLISoakTestSwift`; enabled `NSUnbufferedIO=YES` for immediate console output during Run; and set default soak Run arguments to `--iterations 5 --movetime 500 --log-output`.
- Updated vendored Stockfish subtree to upstream commit `b3a810a1c4201059bb97f6917df3276c03167a50` (official `master` as of 2026-03-11).
- Updated NNUE instructions to use `nn-9a0cc2a62c52.nnue` (big net) and `nn-47fc8b7fff06.nnue` (small net).
- Applied minor Xcode project file tweaks.

## [1.1.0] - 2026-02-09
### Changed
- Updated vendored Stockfish subtree to upstream commit `21b0974f8d1603e695aaa8148ba7fcd28bc47704` (official `master` as of 2026-02-09).
- Updated NNUE instructions to use `nn-3dd094f3dfcf.nnue` (big net) and `nn-37f18f62d772.nnue` (small net).

## [1.0.0] - 2026-01-02
### Added
- Embedded Stockfish as in-process static libraries for iOS and macOS with a minimal Objective-C shim.
- CLI smoke tests (ObjC + Swift) and a SwiftUI smoke test app.
- CLI soak test runner with FEN corpus support.
- NNUE download instructions and required resources layout.
- Integration guide covering subproject and XCFramework workflows.
- Stockfish vendored snapshot at upstream commit `44d5467bbe06789e8a3cbaee87e699e033b3081a`.
