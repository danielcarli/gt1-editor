# gt1-editor: free, unofficial editor for the BOSS GT-1 (Linux, Windows, macOS).
QT += core gui qml quick quickcontrols2 network

CONFIG += c++20 release
TARGET = gt1-editor
TEMPLATE = app

include(gt1-core.pri)

INCLUDEPATH += src

HEADERS += \
    src/app/library.h \
    src/app/pedalslots.h \
    src/app/setlist.h \
    src/app/patchmodel.h \
    src/app/theme.h \
    src/app/translator.h \
    src/app/updater.h \
    src/app/userpresets.h \
    src/app/splash.h

SOURCES += \
    src/main.cpp \
    src/app/library.cpp \
    src/app/pedalslots.cpp \
    src/app/setlist.cpp \
    src/app/patchmodel.cpp \
    src/app/theme.cpp \
    src/app/translator.cpp \
    src/app/updater.cpp \
    src/app/userpresets.cpp \
    src/app/splash.cpp

RESOURCES += src/resources.qrc

# Windows: icon of the .exe (Explorer, taskbar, installer shortcuts).
win32: RC_ICONS = packaging/windows/gt1-editor.ico
