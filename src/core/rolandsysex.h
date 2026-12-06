#pragma once

// Generic Roland SysEx: RQ1 / DT1 with 4-byte, 7-bit addresses and checksum.
// Device-specific values (device id, model id, addresses) live in gt1protocol.h.
// Reference: docs/PLANO.md §3.1, confirmed against the GT-1 in
// docs/protocol/captures/2026-12-06-fase0.md.

#include <QByteArray>
#include <QString>
#include <array>
#include <optional>

namespace roland {

constexpr quint8 Manufacturer = 0x41;
constexpr quint8 CmdRQ1 = 0x11;
constexpr quint8 CmdDT1 = 0x12;

using Address = std::array<quint8, 4>;

struct Target {
    quint8 deviceId;
    QByteArray modelId;
};

quint8 checksum(const QByteArray &bytes);
Address toSize7(int size);
Address addressAdd(const Address &address, int offset);
int addressToInt(const Address &address);

QByteArray encodeRQ1(const Target &target, const Address &address, int size);
QByteArray encodeDT1(const Target &target, const Address &address, const QByteArray &data);

struct Message {
    quint8 deviceId = 0;
    quint8 command = 0;
    Address address{};
    // Data (DT1) or the 4 size bytes (RQ1).
    QByteArray payload;
    bool checksumOk = false;
};

// Parses an RQ1/DT1 for the given model; nothing for any other message.
std::optional<Message> parse(const QByteArray &message, const QByteArray &modelId);

QByteArray identityRequest();

struct IdentityReply {
    quint8 deviceId = 0;
    quint8 manufacturer = 0;
    QByteArray family;
    QByteArray member;
    QByteArray version;
};

std::optional<IdentityReply> parseIdentityReply(const QByteArray &message);

QString toHex(const QByteArray &bytes);
QString toHex(const Address &address);
QByteArray fromHex(const QString &text);
// Printable 7-bit ASCII; anything else becomes a space (patch names).
QString ascii(const QByteArray &bytes);

} // namespace roland
