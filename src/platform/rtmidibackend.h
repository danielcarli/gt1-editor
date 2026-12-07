#pragma once

#include <memory>

#include "core/midiport.h"

class RtMidiIn;
class RtMidiOut;

// MIDI through RtMidi: ALSA on Linux, WinMM on Windows, CoreMIDI on macOS.
class RtMidiBackend : public MidiBackend {
public:
    RtMidiBackend();
    ~RtMidiBackend() override;

    QList<MidiPortInfo> listPorts() override;
    std::unique_ptr<MidiConnection> open(const MidiPortInfo &port) override;

    // The name an input and an output of the same device share.
    static QString pairKey(const QString &name);

private:
    // Kept open only to enumerate ports.
    std::unique_ptr<RtMidiIn> m_probeIn;
    std::unique_ptr<RtMidiOut> m_probeOut;
};
