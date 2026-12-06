# Core (protocol, device logic) and the RtMidi platform layer. Shared by the app
# and the tests. The core uses QtCore only: no GUI.

INCLUDEPATH += $$PWD/src $$PWD/third_party/rtmidi

# Parameter and block tables (scripts/gen-params.py, scripts/gen-blocks.py).
RESOURCES += $$PWD/src/data/data.qrc

HEADERS += \
    $$PWD/src/core/rolandsysex.h \
    $$PWD/src/core/gt1protocol.h \
    $$PWD/src/core/gt1blocks.h \
    $$PWD/src/core/gt1params.h \
    $$PWD/src/core/gt1patch.h \
    $$PWD/src/core/midisummary.h \
    $$PWD/src/core/midiport.h \
    $$PWD/src/core/midilogmodel.h \
    $$PWD/src/core/gt1device.h \
    $$PWD/src/platform/rtmidibackend.h \
    $$PWD/third_party/rtmidi/RtMidi.h

SOURCES += \
    $$PWD/src/core/rolandsysex.cpp \
    $$PWD/src/core/gt1blocks.cpp \
    $$PWD/src/core/gt1params.cpp \
    $$PWD/src/core/gt1patch.cpp \
    $$PWD/src/core/midisummary.cpp \
    $$PWD/src/core/midilogmodel.cpp \
    $$PWD/src/core/gt1device.cpp \
    $$PWD/src/platform/rtmidibackend.cpp \
    $$PWD/third_party/rtmidi/RtMidi.cpp

# RtMidi picks its API per platform.
linux {
    DEFINES += __LINUX_ALSA__
    LIBS += -lasound -lpthread
}
win32 {
    DEFINES += __WINDOWS_MM__
    LIBS += -lwinmm
}
macx {
    DEFINES += __MACOSX_CORE__
    LIBS += -framework CoreMIDI -framework CoreAudio -framework CoreFoundation
    # Qt 6.8.3 + recent Apple Clang on ARM: qyieldcpu.h needs <arm_acle.h>.
    QMAKE_CXXFLAGS += -include $$PWD/src/platform/macos_arm_acle.h
}
