QT += core gui testlib network
CONFIG += c++20 testcase
TARGET = gt1-editor_tests
TEMPLATE = app

include(../gt1-core.pri)
INCLUDEPATH += ../src

HEADERS += ../src/app/library.h ../src/app/pedalslots.h ../src/app/setlist.h ../src/app/patchmodel.h ../src/app/theme.h ../src/app/translator.h ../src/app/updater.h ../src/app/userpresets.h fakemidi.h
SOURCES += gt1-editor_tests.cpp ../src/app/library.cpp ../src/app/pedalslots.cpp ../src/app/setlist.cpp ../src/app/patchmodel.cpp ../src/app/theme.cpp ../src/app/translator.cpp ../src/app/updater.cpp ../src/app/userpresets.cpp
DEFINES += SRCDIR=\\\"$$PWD\\\"
