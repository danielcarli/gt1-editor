#pragma once

// GT-1 protocol constants. Every value must have a source in
// docs/protocol/gt1-address-map.md.

#include <QList>
#include <array>
#include <utility>

#include "gt1patch.h"
#include "rolandsysex.h"

namespace gt1 {

// CONFIRMED: RQ1 with device id 0x10 gets no answer; 0x00 does.
// docs/protocol/captures/2026-12-06-fase0.md
constexpr quint8 DeviceId = 0x00;

// CONFIRMED: docs/protocol/captures/2026-12-06-fase0.md
inline const QByteArray ModelId = QByteArray::fromHex("00000030");

inline roland::Target target() { return {DeviceId, ModelId}; }

// CONFIRMED: Identity Reply family code.
inline const QByteArray IdentityFamily = QByteArray::fromHex("3003");

// Name of the patch currently playing, 16 ASCII bytes.
// CONFIRMED: followed the pedal from "TWEED CLEAN" to "Like a Stone 1".
constexpr roland::Address TempPatchName{0x60, 0x00, 0x00, 0x00};
constexpr int PatchNameSize = 16;

// ── Patch memory ──────────────────────────────────────────────────────────
// Sources: docs/protocol/research/gt1-map-draft.md §1 and §3, confirmed by
// reads in docs/protocol/captures/2026-12-06-patch-memory.md.

// Edit buffer (the sound playing now). CONFIRMED.
constexpr roland::Address TempPatch{0x60, 0x00, 0x00, 0x00};

// User patches U01-U99. CONFIRMED: all 99 names read back.
constexpr int UserPatchCount = 99;
inline roland::Address userPatch(int index) {
    return {quint8(0x10 + (index >> 7)), quint8(index & 0x7f), 0x00, 0x00};
}

// A whole patch runs from 60 00 00 00 to 60 00 11 19 (gt1::PatchSize), with no
// bytes at 60 00 10 00-10 0F. CONFIRMED: RQ1 of 1024 bytes at 60 00 00 00 and
// 60 00 08 00 return 1024 bytes each (DT1 of up to 241 bytes); at 60 00 10 00
// the unit answers from 60 00 10 10 with 138 bytes, ending at 11 19.
// Reads that cover it: {offset, size}, offsets counted in 7-bit address space.
inline constexpr std::array<std::pair<int, int>, 3> PatchReads{{{0, 1024}, {1024, 1024}, {0x810, 138}}};

// Areas written when sending a whole patch to the edit buffer, as BOSS TONE
// STUDIO does (S2 protocol.md, "Load a whole patch"): {offset, size}. The user
// text areas (60 00 0B 00-60 00 10 0F) are never written. The last BTS chunk
// (11 00, 64 bytes) is cut to the 26 bytes the unit reports as part of the patch.
inline constexpr std::array<std::pair<int, int>, 24> PatchWrites{{
    {0x0000, 64}, {0x0050, 48}, {0x0080, 64}, {0x00C0, 64}, {0x0100, 65}, {0x0141, 63},
    {0x0180, 64}, {0x01C0, 64}, {0x0200, 64}, {0x0241, 63}, {0x0281, 63}, {0x02C0, 64},
    {0x0300, 64}, {0x0340, 64}, {0x0380, 64}, {0x03C0, 64}, {0x0400, 64}, {0x0450, 48},
    {0x0490, 48}, {0x04D0, 48}, {0x0510, 33}, {0x0810, 64}, {0x0850, 48}, {0x0880, 26},
}};

// Editor mode: DT1 01 on connect before writing, 00 when done. The unit ignores
// patch_write without it. Sources: S2 protocol.md ("verified"); S1 sends the
// same DT1 with its identity request (globalVariables.h:39).
constexpr roland::Address EditorMode{0x7F, 0x00, 0x00, 0x01};

// Number of the patch playing now, 2 bytes hi lo, hi*128+lo: 0-98 = U01-U99,
// 99-197 = P01-P99. Reading it is CONFIRMED (00 00 with U01 active). Writing
// it in editor mode switches patch: S2 protocol.md (Memory map, "verified");
// S1 numbers it differently, so Gt1Device::selectUserPatch checks the result.
constexpr roland::Address CurrentPatchNumber{0x00, 0x01, 0x00, 0x00};

// patch_write: stores the edit buffer into user patch hi*128+lo (0 = U01).
// Source: S2 protocol.md, Commands ("verified").
constexpr roland::Address PatchWrite{0x7F, 0x00, 0x01, 0x04};

// Bytes the unit changes by itself in the edit buffer. HYPOTHESIS: FV level
// (60 00 06 33) follows the expression pedal; it read 98 in the edit buffer
// and 100 in the selected slot (captures/2026-12-06-patch-memory.md).
inline const QList<int> VolatileOffsets{6 * 128 + 0x33};

// Wait at least this long after a reply before the next message (S2, Timing).
constexpr int MessageGapMs = 50;

// The pedal's MIDI port name contains this on every OS.
inline const QString PortNameHint = QStringLiteral("GT-1");

} // namespace gt1
