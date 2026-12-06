# Developer tool: checks suggested-preset recipes against the GT-1 tables and
# prints the vocabulary recipes can use. Not shipped with the app.
QT += core
QT -= gui
CONFIG += c++20 console
CONFIG -= app_bundle
TARGET = presetcheck
TEMPLATE = app

include(../../gt1-core.pri)
SOURCES += main.cpp
