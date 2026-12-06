#include "midisummary.h"

#include "gt1protocol.h"

using namespace roland;

QString summarizeMidi(const QByteArray &m) {
    if (m.isEmpty())
        return {};
    const quint8 status = quint8(m[0]);
    if (status == 0xf0) {
        if (m == identityRequest())
            return QStringLiteral("Identity Request");
        if (const auto id = parseIdentityReply(m))
            return QStringLiteral("Identity Reply · family %1 · dev %2").arg(toHex(id->family), toHex(QByteArray(1, char(id->deviceId))));
        if (const auto r = parse(m, gt1::ModelId)) {
            const QString check = r->checksumOk ? QString() : QStringLiteral(" · CHECKSUM ERR");
            if (r->command == CmdDT1) {
                bool printable = true;
                for (const char b : r->payload)
                    printable = printable && quint8(b) >= 0x20 && quint8(b) < 0x7f;
                const QString text = ascii(r->payload).trimmed();
                const QString quoted = printable && !text.isEmpty() ? QStringLiteral(" · \"%1\"").arg(text) : QString();
                return QStringLiteral("DT1 %1 · %2 B%3%4").arg(toHex(r->address)).arg(r->payload.size()).arg(quoted, check);
            }
            Address size{};
            for (int i = 0; i < 4 && i < r->payload.size(); ++i)
                size[i] = quint8(r->payload[i]);
            return QStringLiteral("RQ1 %1 · %2 B%3").arg(toHex(r->address)).arg(addressToInt(size)).arg(check);
        }
        return QStringLiteral("SysEx · %1 B").arg(m.size());
    }
    const int channel = (status & 0x0f) + 1;
    const int d1 = m.size() > 1 ? quint8(m[1]) : 0;
    const int d2 = m.size() > 2 ? quint8(m[2]) : 0;
    switch (status & 0xf0) {
    case 0xc0: return QStringLiteral("Program Change %1 · ch %2").arg(d1).arg(channel);
    case 0xb0: return QStringLiteral("Control Change %1 = %2 · ch %3").arg(d1).arg(d2).arg(channel);
    case 0x90: return QStringLiteral("Note On %1 · ch %2").arg(d1).arg(channel);
    case 0x80: return QStringLiteral("Note Off %1 · ch %2").arg(d1).arg(channel);
    default: return toHex(m);
    }
}
