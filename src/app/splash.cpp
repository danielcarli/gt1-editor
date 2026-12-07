// SPDX-License-Identifier: GPL-3.0-or-later
#include "app/splash.h"

#include <QElapsedTimer>
#include <QGuiApplication>
#include <QPainter>
#include <QPainterPath>
#include <QScreen>

Splash::Splash(const QString &message, const QColor &accent)
    : m_message(message), m_accent(accent.isValid() ? accent : QColor("#7f7fd5")) {
    // On top: it now stays a moment after the main window shows.
    setFlags(Qt::SplashScreen | Qt::FramelessWindowHint | Qt::WindowStaysOnTopHint);
    setTitle(QStringLiteral("GT-1 Editor"));
    const QSize size(360, 150);
    // A fixed size also tells tiling compositors (Hyprland) to float it.
    setMinimumSize(size);
    setMaximumSize(size);
    resize(size);
    if (QScreen *screen = QGuiApplication::primaryScreen())
        setPosition(screen->geometry().center() - QPoint(size.width() / 2, size.height() / 2));
}

void Splash::showNow() {
    show();
    QElapsedTimer t;
    t.start();
    while (!isExposed() && t.elapsed() < 300)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
    QCoreApplication::processEvents();
}

void Splash::paintEvent(QPaintEvent *) {
    QPainter p(this);
    p.setRenderHint(QPainter::Antialiasing);
    p.fillRect(QRect(QPoint(0, 0), size()), QColor("#151413"));

    // The logo: three bars, as in the title bar.
    const QColor bars[] = {QColor("#ece6d8"), m_accent, QColor("#a69b8a")};
    const int heights[] = {26, 18, 22};
    const int top = 44;
    for (int i = 0; i < 3; ++i) {
        QPainterPath bar;
        bar.addRoundedRect(QRectF(32 + i * 14, top + (26 - heights[i]) / 2.0, 10, heights[i]), 5, 5);
        p.fillPath(bar, bars[i]);
    }

    QFont title(QStringLiteral("Space Grotesk"));
    title.setPixelSize(26);
    title.setBold(true);
    p.setFont(title);
    p.setPen(QColor("#f1ece2"));
    p.drawText(QRect(86, top - 6, 260, 38), Qt::AlignLeft | Qt::AlignVCenter, QStringLiteral("gt1 editor"));

    QFont text(QStringLiteral("Space Grotesk"));
    text.setPixelSize(14);
    p.setFont(text);
    p.setPen(QColor("#8f887c"));
    p.drawText(QRect(32, 92, 300, 24), Qt::AlignLeft | Qt::AlignVCenter, m_message);
}
