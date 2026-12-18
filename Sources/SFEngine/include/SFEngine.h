//
// StockfishEmbedded embeds Stockfish as an in-process engine for Apple platforms.
//
// See README.md and ThirdParty/Stockfish/Copying.txt for upstream attribution and license details.
//
// Licensed under the GNU General Public License v3.0.
// You may obtain a copy of the License at: https://www.gnu.org/licenses/gpl-3.0.html
// See the LICENSE file for more information.
//

// Objective-C wrapper exposing Stockfish as an in-process engine.

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^NS_SWIFT_SENDABLE SFLineHandler)(NSString *line);

/// Thin Objective-C wrapper around the embedded Stockfish UCI loop.
/// - Owns a dedicated engine thread.
/// - Forwards each UCI output line through `SFLineHandler`.
/// - `start` is idempotent; `stop` is safe to call multiple times.
/// - `suspend`/`resume` temporarily release process-wide stream ownership while
///   preserving this instance's loaded engine state.
/// - Only one `SFEngine` may be active in a process at a time because the
///   embedded UCI shim temporarily redirects process-wide C++ standard streams.
@interface SFEngine : NSObject

/// The official network filename expected by the vendored Stockfish snapshot.
/// Callers may bundle or download this file, but SwiftPM does not fetch it.
@property(class, nonatomic, readonly, copy) NSString *defaultNetworkFileName;

/// Creates an engine that discards UCI output. Prefer `initWithLineHandler:`
/// when the caller needs engine responses. SwiftPM builds require the external
/// network initializer instead; without it, `start` cannot enter the UCI loop,
/// and this initializer discards the diagnostic line.
- (instancetype)init;

/// Creates an engine with a line handler called for each output line.
/// The handler is invoked in order on a wrapper-owned serial background queue;
/// dispatch to the main queue if you need to update UI. It is safe to call
/// `stop` from the handler. SwiftPM builds require the external network
/// initializer instead; calling `start` on this instance reports an
/// `info string StockfishEmbedded error` line.
- (instancetype)initWithLineHandler:(SFLineHandler)handler NS_DESIGNATED_INITIALIZER;

/// Creates an engine that loads its NNUE network from a caller-provided local
/// file URL. SwiftPM clients must use this initializer before calling `start`.
/// The path may include spaces and tabs. Line breaks are rejected.
///
/// Network compatibility is checked on the engine's background thread when
/// `start` is called. A missing, unreadable, or incompatible file reports an
/// `info string StockfishEmbedded error` line and the UCI loop is not entered.
/// Keep the file available and unchanged for the lifetime of this engine.
- (instancetype)initWithNetworkFileURL:(NSURL *)networkFileURL
                           lineHandler:(SFLineHandler)handler NS_DESIGNATED_INITIALIZER;

/// Starts the engine loop on a background thread. This does not send `uci` or
/// `isready`; send those commands and wait for `uciok` and `readyok` before
/// searching. Startup failures are reported to the line handler as an
/// `info string StockfishEmbedded error` line.
- (void)start;

/// Temporarily exits the UCI loop and releases process-wide stream ownership
/// without discarding the loaded engine or NNUE network. Call this only after
/// the current search has produced `bestmove`. A suspended engine accepts no
/// commands until `resume` is called.
- (void)suspend;

/// Resumes a previously suspended engine on a new background UCI-loop thread.
/// This is a no-op unless the engine is suspended. Only one embedded engine may
/// be active in the process, just as with `start`.
- (void)resume;

/// Sends a single trusted UCI command line (one trailing newline is optional).
/// Safe to call from any thread while the engine is running.
/// Empty commands are ignored. Multiline, NUL-containing, oversized, and
/// unsupported debug-log commands are rejected and reported to the line
/// handler as an `info string` error. Commands sent while the engine is not
/// running are ignored.
- (void)sendCommand:(NSString *)command;

/// Sends "stop" then "quit" and tears down the engine thread.
/// This discards any state preserved by `suspend` and is a terminal transition,
/// even when called before `start`. This call waits for the engine thread to
/// finish; create a new instance for another session.
- (void)stop;

@end

NS_ASSUME_NONNULL_END
