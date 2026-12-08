// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QColor>
#include <QElapsedTimer>
#include <QRasterWindow>
#include <QString>
#include <QTimer>

// A small "loading" window shown while the QML interface is built. Painted
// with QPainter, so it appears before the QML engine starts.
//
// The logo's three bars light up one by one and go out one by one, over and
// over, while it is open. The frame comes from the time since it opened, so
// it stays smooth when the event loop only gets a moment now and then (main.cpp
// builds the interface in slices for that).
class Splash : public QRasterWindow {
public:
    Splash(const QString &message, const QColor &accent);
    // Shows it and waits (at most a moment) until it is on screen.
    void showNow();

    // How bright each bar is (0 = out, 1 = lit) at a time into the animation.
    static double barLevel(int bar, qint64 ms);
    static constexpr int CycleMs = 2400;

protected:
    void paintEvent(QPaintEvent *event) override;

private:
    QString m_message;
    QColor m_accent;
    QElapsedTimer m_clock;
    QTimer m_frames;
};
