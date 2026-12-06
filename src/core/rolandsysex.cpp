#include "rolandsysex.h"

#include <stdexcept>

namespace roland {

quint8 checksum(const QByteArray &bytes) {
    int sum = 0;
    for (const char b : bytes)
        sum += quint8(b);
    return quint8((128 - (sum % 128)) % 128);
}

Address toSize7(int size) {
    if (size < 0 || size > 0x0fffffff)
        throw std::out_of_range("size out of range");
    return {quint8((size >> 21) & 0x7f), quint8((size >> 14) & 0x7f), quint8((size >> 7) & 0x7f), quint8(size & 0x7f)};
}

int addressToInt(const Address &a) {
    return (a[0] << 21) | (a[1] << 14) | (a[2] << 7) | a[3];
}

Address addressAdd(const Address &address, int offset) {
    return toSize7(addressToInt(address) + offset);
}

static void require7bit(const QByteArray &bytes, const char *what) {
    for (const char b : bytes)
        if (quint8(b) > 0x7f)
            throw std::invalid_argument(std::string(what) + " is not 7-bit");
}

static QByteArray bytesOf(const Address &a) {
    return QByteArray(reinterpret_cast<const char *>(a.data()), 4);
}

static QByteArray frame(const Target &target, quint8 command, const QByteArray &body) {
    QByteArray out;
    out.append(char(0xf0)).append(char(Manufacturer)).append(char(target.deviceId));
    out.append(target.modelId).append(char(command)).append(body);
    out.append(char(checksum(body))).append(char(0xf7));
    return out;
}

QByteArray encodeRQ1(const Target &target, const Address &address, int size) {
    require7bit(bytesOf(address), "address");
    return frame(target, CmdRQ1, bytesOf(address) + bytesOf(toSize7(size)));
}

QByteArray encodeDT1(const Target &target, const Address &address, const QByteArray &data) {
    require7bit(bytesOf(address), "address");
    require7bit(data, "data");
    return frame(target, CmdDT1, bytesOf(address) + data);
}

std::optional<Message> parse(const QByteArray &m, const QByteArray &modelId) {
    const int head = 3 + modelId.size(); // F0 41 dev <model>
    if (m.size() < head + 1 + 4 + 2 || quint8(m[0]) != 0xf0 || quint8(m[1]) != Manufacturer || quint8(m.back()) != 0xf7)
        return std::nullopt;
    if (m.mid(3, modelId.size()) != modelId)
        return std::nullopt;
    const quint8 command = quint8(m[head]);
    if (command != CmdRQ1 && command != CmdDT1)
        return std::nullopt;
    const QByteArray body = m.mid(head + 1, m.size() - head - 3);
    Message msg;
    msg.deviceId = quint8(m[2]);
    msg.command = command;
    for (int i = 0; i < 4; ++i)
        msg.address[i] = quint8(body[i]);
    msg.payload = body.mid(4);
    msg.checksumOk = checksum(body) == quint8(m[m.size() - 2]);
    return msg;
}

QByteArray identityRequest() {
    return QByteArray::fromHex("F07E7F0601F7");
}

std::optional<IdentityReply> parseIdentityReply(const QByteArray &m) {
    if (m.size() != 15 || quint8(m[0]) != 0xf0 || quint8(m[1]) != 0x7e || m[3] != 0x06 || m[4] != 0x02)
        return std::nullopt;
    return IdentityReply{quint8(m[2]), quint8(m[5]), m.mid(6, 2), m.mid(8, 2), m.mid(10, 4)};
}

QString toHex(const QByteArray &bytes) {
    return QString::fromLatin1(bytes.toHex(' ').toUpper());
}

QString toHex(const Address &address) {
    return toHex(bytesOf(address));
}

QByteArray fromHex(const QString &text) {
    return QByteArray::fromHex(text.toLatin1());
}

QString ascii(const QByteArray &bytes) {
    QString out;
    out.reserve(bytes.size());
    for (const char b : bytes)
        out.append(quint8(b) >= 0x20 && quint8(b) < 0x7f ? QChar(b) : QChar(' '));
    return out;
}

} // namespace roland
