// SPDX-License-Identifier: GPL-3.0-or-later
#include "app/splash.h"

#include <algorithm>
#include <cmath>
#include <numbers>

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

    m_clock.start();
    m_frames.setInterval(16);
    QObject::connect(&m_frames, &QTimer::timeout, this, [this] { update(); });
    m_frames.start();
}

void Splash::showNow() {
    show();
    QElapsedTimer t;
    t.start();
    while (!isExposed() && t.elapsed() < 300)
        QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
    QCoreApplication::processEvents();
}

// One cycle: the bars light up left to right, stay lit a moment, go out left
// to right, and stay out a moment. Each change eases in and out.
double Splash::barLevel(int bar, qint64 ms) {
    constexpr int step = 250;   // between one bar and the next
    constexpr int fade = 320;   // one bar lighting up or going out
    constexpr int outAt = 1100; // the first bar starts going out
    const double t = double(ms % CycleMs);
    const auto ease = [](double x) {
        x = std::clamp(x, 0.0, 1.0);
        return 0.5 - 0.5 * std::cos(x * std::numbers::pi);
    };
    const double on = ease((t - bar * step) / fade);
    const double off = ease((t - outAt - bar * step) / fade);
    return on - off;
}

void Splash::paintEvent(QPaintEvent *) {
    QPainter p(this);
    p.setRenderHint(QPainter::Antialiasing);
    const QColor background("#151413");
    p.fillRect(QRect(QPoint(0, 0), size()), background);

    // The logo: three bars, as in the title bar. Out, a bar is a faint shape
    // of its colour; lit, the full colour with a soft glow.
    const QColor bars[] = {QColor("#ece6d8"), m_accent, QColor("#a69b8a")};
    const int heights[] = {26, 18, 22};
    const int top = 44;
    const qint64 now = m_clock.elapsed();
    for (int i = 0; i < 3; ++i) {
        const double level = barLevel(i, now);
        const QRectF rect(32 + i * 14, top + (26 - heights[i]) / 2.0, 10, heights[i]);
        if (level > 0.01) {
            QColor glow = bars[i];
            glow.setAlphaF(0.22 * level);
            QPainterPath halo;
            halo.addRoundedRect(rect.adjusted(-3, -3, 3, 3), 8, 8);
            p.fillPath(halo, glow);
        }
        QColor color = bars[i];
        color.setAlphaF(0.16 + 0.84 * level);
        QPainterPath bar;
        bar.addRoundedRect(rect, 5, 5);
        p.fillPath(bar, color);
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
