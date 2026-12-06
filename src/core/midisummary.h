#pragma once

#include <QByteArray>
#include <QString>

// One-line human description of a MIDI message, for the monitor.
QString summarizeMidi(const QByteArray &message);
