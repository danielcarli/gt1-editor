// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QRasterWindow>
#include <QColor>
#include <QString>

// A small "loading" window shown while the QML interface is built. Painted
// with QPainter, so it appears before the QML engine starts.
class Splash : public QRasterWindow {
public:
    Splash(const QString &message, const QColor &accent);
    // Shows it and waits (at most a moment) until it is on screen.
    void showNow();

protected:
    void paintEvent(QPaintEvent *event) override;

private:
    QString m_message;
    QColor m_accent;
};
