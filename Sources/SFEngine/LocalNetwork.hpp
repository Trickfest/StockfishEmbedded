//
// StockfishEmbedded embeds Stockfish as an in-process engine for Apple platforms.
//
// See README.md and ThirdParty/Stockfish/Copying.txt for upstream attribution and license details.
//
// Licensed under the GNU General Public License v3.0.
// You may obtain a copy of the License at: https://www.gnu.org/licenses/gpl-3.0.html
// See the LICENSE file for more information.
//

#pragma once

// The legacy Xcode targets also prefix the Objective-C++ API bridge. It
// deliberately knows only about EmbeddedUCISession, not Stockfish internals.
#ifndef __OBJC__

// Stockfish has no build switch for disabling Unix network sharing on Apple.
// Select its existing aligned, local allocation directly instead of first
// probing /tmp and setting up a socket. Include before any NNUE replication
// is instantiated, in both the package and the legacy static libraries.
#include "nnue/network.h"
#include "shm.h"

namespace Stockfish {

template<>
inline SystemWideSharedConstant<Eval::NNUE::Network>::SystemWideSharedConstant(
    const Eval::NNUE::Network& value, usize /* discriminator */)
    : backend(std::in_place_type<SharedMemoryBackendFallback<Eval::NNUE::Network>>, "", value) {}

}  // namespace Stockfish

#endif
