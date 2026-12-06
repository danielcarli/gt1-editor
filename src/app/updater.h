// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QObject>
#include <QString>
#include <QUrl>

class QNetworkAccessManager;
class QNetworkReply;
class QProcess;

// Checks the latest GitHub release and, when it is newer, downloads the
// package for this system and installs it: the Windows installer, the
// .deb/.rpm (through pkexec), or the macOS .dmg (opened for the user to
// drag). Other installs (AUR, built from source) get the release page.
// Nothing runs until the user asks: no check at start-up.
class Updater : public QObject {
    Q_OBJECT
    // idle, checking, current, none (no release yet), available,
    // downloading, installing, installed, opened (dmg), error
    Q_PROPERTY(QString state READ state NOTIFY changed)
    Q_PROPERTY(QString latest READ latest NOTIFY changed)
    Q_PROPERTY(double progress READ progress NOTIFY changed)
    Q_PROPERTY(QString error READ error NOTIFY changed)
    // windows, macos, deb, rpm, or manual (open the release page)
    Q_PROPERTY(QString kind READ kind CONSTANT)
    Q_PROPERTY(bool canInstall READ canInstall CONSTANT)
    Q_PROPERTY(QString command READ command NOTIFY changed) // to type by hand if pkexec fails

public:
    explicit Updater(QObject *parent = nullptr);

    QString state() const { return m_state; }
    QString latest() const { return m_latest; }
    double progress() const { return m_progress; }
    QString error() const { return m_error; }
    QString kind() const { return m_kind; }
    bool canInstall() const { return m_kind != QLatin1String("manual"); }
    QString command() const;

    Q_INVOKABLE void check();
    Q_INVOKABLE void update();
    Q_INVOKABLE void cancel();
    Q_INVOKABLE void openReleasePage() const;
    Q_INVOKABLE void restart();
    Q_INVOKABLE void reset();

    // "v0.10.1" > "0.9"? Missing parts count as 0; a leading "v" is ignored.
    static bool isNewer(const QString &candidate, const QString &current);
    // Release asset for an install kind (the fixed names the CI publishes).
    static QString assetFor(const QString &kind);
    // How this copy was installed, from where the executable is.
    static QString detectKind();

    static const char *const Repo;

signals:
    void changed();

private:
    void set(const QString &state, const QString &error = {});
    void install();

    QNetworkAccessManager *m_net = nullptr;
    QNetworkReply *m_reply = nullptr;
    QProcess *m_proc = nullptr;
    QString m_state = QStringLiteral("idle");
    QString m_latest;
    QUrl m_assetUrl;
    QUrl m_pageUrl;
    QString m_file;
    double m_progress = 0;
    QString m_error;
    QString m_kind;
};
