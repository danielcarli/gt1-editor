// SPDX-License-Identifier: GPL-3.0-or-later
#include "app/updater.h"

#include <QCoreApplication>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QProcess>
#include <QStandardPaths>
#include <QVersionNumber>

const char *const Updater::Repo = "danielcarli/gt1-editor";

Updater::Updater(QObject *parent) : QObject(parent), m_kind(detectKind()) {
    m_pageUrl = QUrl(QStringLiteral("https://github.com/%1/releases/latest").arg(QLatin1String(Repo)));
}

bool Updater::isNewer(const QString &candidate, const QString &current) {
    auto parse = [](QString v) {
        v = v.trimmed();
        if (v.startsWith(u'v') || v.startsWith(u'V'))
            v.remove(0, 1);
        return QVersionNumber::fromString(v).normalized();
    };
    const QVersionNumber a = parse(candidate), b = parse(current);
    return !a.isNull() && QVersionNumber::compare(a, b) > 0;
}

QString Updater::assetFor(const QString &kind) {
    if (kind == QLatin1String("windows"))
        return QStringLiteral("gt1-editor-windows-x64-setup.exe");
    if (kind == QLatin1String("macos"))
        return QStringLiteral("gt1-editor-macos.dmg");
    if (kind == QLatin1String("deb"))
        return QStringLiteral("gt1-editor-linux-amd64.deb");
    if (kind == QLatin1String("rpm"))
        return QStringLiteral("gt1-editor-linux-x86_64.rpm");
    return {};
}

QString Updater::detectKind() {
#if defined(Q_OS_WIN)
    // Only the installed copy updates itself; the .zip one gets the page.
    const QString dir = QDir::cleanPath(QCoreApplication::applicationDirPath());
    if (QFile::exists(dir + QStringLiteral("/unins000.exe")))
        return QStringLiteral("windows");
    return QStringLiteral("manual");
#elif defined(Q_OS_MACOS)
    return QStringLiteral("macos");
#else
    // The .deb/.rpm put the app in /opt/gt1-editor; the AUR package and a
    // build from source do not.
    if (!QCoreApplication::applicationDirPath().startsWith(QLatin1String("/opt/gt1-editor")))
        return QStringLiteral("manual");
    if (QFile::exists(QStringLiteral("/usr/bin/dpkg")))
        return QStringLiteral("deb");
    if (QFile::exists(QStringLiteral("/usr/bin/rpm")))
        return QStringLiteral("rpm");
    return QStringLiteral("manual");
#endif
}

QString Updater::command() const {
    if (m_file.isEmpty())
        return {};
    if (m_kind == QLatin1String("deb"))
        return QStringLiteral("sudo apt install '%1'").arg(m_file);
    if (m_kind == QLatin1String("rpm")) {
        if (QFile::exists(QStringLiteral("/usr/bin/zypper")))
            return QStringLiteral("sudo zypper install --allow-unsigned-rpm '%1'").arg(m_file);
        return QStringLiteral("sudo dnf install '%1'").arg(m_file);
    }
    return {};
}

void Updater::set(const QString &state, const QString &error) {
    m_state = state;
    m_error = error;
    emit changed();
}

void Updater::reset() {
    if (m_state == QLatin1String("checking") || m_state == QLatin1String("downloading")
        || m_state == QLatin1String("installing"))
        return;
    set(QStringLiteral("idle"));
}

void Updater::check() {
    if (m_reply || m_state == QLatin1String("installing"))
        return;
    if (!m_net)
        m_net = new QNetworkAccessManager(this);
    QNetworkRequest req(QUrl(QStringLiteral("https://api.github.com/repos/%1/releases/latest").arg(QLatin1String(Repo))));
    req.setRawHeader("Accept", "application/vnd.github+json");
    req.setHeader(QNetworkRequest::UserAgentHeader,
                  QStringLiteral("gt1-editor/%1").arg(QCoreApplication::applicationVersion()));
    req.setTransferTimeout(15000);
    set(QStringLiteral("checking"));
    m_reply = m_net->get(req);
    connect(m_reply, &QNetworkReply::finished, this, [this] {
        QNetworkReply *r = m_reply;
        m_reply = nullptr;
        r->deleteLater();
        const int status = r->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (status == 404) { // no release published yet
            set(QStringLiteral("none"));
            return;
        }
        if (r->error() != QNetworkReply::NoError) {
            set(QStringLiteral("error"), r->errorString());
            return;
        }
        const QJsonObject rel = QJsonDocument::fromJson(r->readAll()).object();
        m_latest = rel.value(u"tag_name").toString();
        if (m_latest.startsWith(u'v'))
            m_latest.remove(0, 1);
        const QString page = rel.value(u"html_url").toString();
        if (page.startsWith(QLatin1String("https://github.com/")))
            m_pageUrl = QUrl(page);
        m_assetUrl.clear();
        const QString want = assetFor(m_kind);
        for (const QJsonValue &a : rel.value(u"assets").toArray()) {
            const QJsonObject o = a.toObject();
            const QString url = o.value(u"browser_download_url").toString();
            if (!want.isEmpty() && o.value(u"name").toString() == want && url.startsWith(QLatin1String("https://github.com/")))
                m_assetUrl = QUrl(url);
        }
        if (m_latest.isEmpty()) {
            set(QStringLiteral("error"), tr("The answer from GitHub could not be read."));
            return;
        }
        set(isNewer(m_latest, QCoreApplication::applicationVersion()) ? QStringLiteral("available")
                                                                       : QStringLiteral("current"));
    });
}

void Updater::update() {
    if (m_state != QLatin1String("available") && m_state != QLatin1String("error"))
        return;
    if (!canInstall() || !m_assetUrl.isValid()) {
        openReleasePage();
        return;
    }
    const QString dir = QStandardPaths::writableLocation(QStandardPaths::TempLocation) + QStringLiteral("/gt1-editor-update");
    QDir().mkpath(dir);
    m_file = dir + u'/' + assetFor(m_kind);
    QFile::remove(m_file);

    QNetworkRequest req(m_assetUrl);
    req.setHeader(QNetworkRequest::UserAgentHeader,
                  QStringLiteral("gt1-editor/%1").arg(QCoreApplication::applicationVersion()));
    m_progress = 0;
    set(QStringLiteral("downloading"));
    m_reply = m_net->get(req);
    auto *out = new QFile(m_file, m_reply);
    if (!out->open(QIODevice::WriteOnly)) {
        m_reply->abort();
        set(QStringLiteral("error"), tr("Could not save the download in %1.").arg(dir));
        return;
    }
    connect(m_reply, &QNetworkReply::readyRead, this, [this, out] { out->write(m_reply->readAll()); });
    connect(m_reply, &QNetworkReply::downloadProgress, this, [this](qint64 got, qint64 total) {
        m_progress = total > 0 ? double(got) / double(total) : 0;
        emit changed();
    });
    connect(m_reply, &QNetworkReply::finished, this, [this, out] {
        QNetworkReply *r = m_reply;
        m_reply = nullptr;
        r->deleteLater();
        out->write(r->readAll());
        out->close();
        if (r->error() != QNetworkReply::NoError) {
            QFile::remove(m_file);
            set(r->error() == QNetworkReply::OperationCanceledError ? QStringLiteral("available") : QStringLiteral("error"),
                r->error() == QNetworkReply::OperationCanceledError ? QString() : r->errorString());
            return;
        }
        install();
    });
}

void Updater::cancel() {
    if (m_reply && m_state == QLatin1String("downloading"))
        m_reply->abort();
}

void Updater::install() {
    if (m_kind == QLatin1String("windows")) {
        // The installer replaces this copy and starts the editor again
        // (its [Run] entry for silent installs), so quit to free the files.
        if (!QProcess::startDetached(m_file, {QStringLiteral("/SILENT"), QStringLiteral("/SP-"),
                                              QStringLiteral("/NOCANCEL"), QStringLiteral("/CLOSEAPPLICATIONS")})) {
            set(QStringLiteral("error"), tr("The installer did not start."));
            return;
        }
        set(QStringLiteral("installing"));
        QCoreApplication::quit();
        return;
    }
    if (m_kind == QLatin1String("macos")) {
        QDesktopServices::openUrl(QUrl::fromLocalFile(m_file));
        set(QStringLiteral("opened"));
        return;
    }
    // .deb/.rpm: installing needs root; pkexec asks for the password.
    const QString pkexec = QStandardPaths::findExecutable(QStringLiteral("pkexec"));
    if (pkexec.isEmpty()) {
        set(QStringLiteral("error"), tr("Could not ask for the administrator password (pkexec is missing)."));
        return;
    }
    QStringList args;
    if (m_kind == QLatin1String("deb"))
        args = {QStringLiteral("/usr/bin/apt-get"), QStringLiteral("install"), QStringLiteral("-y"), m_file};
    else if (QFile::exists(QStringLiteral("/usr/bin/zypper")))
        args = {QStringLiteral("/usr/bin/zypper"), QStringLiteral("--non-interactive"), QStringLiteral("install"),
                QStringLiteral("--allow-unsigned-rpm"), m_file};
    else
        args = {QStringLiteral("/usr/bin/dnf"), QStringLiteral("install"), QStringLiteral("-y"), m_file};

    if (!m_proc) {
        m_proc = new QProcess(this);
        m_proc->setProcessChannelMode(QProcess::MergedChannels);
        connect(m_proc, &QProcess::finished, this, [this](int code, QProcess::ExitStatus st) {
            if (st == QProcess::NormalExit && code == 0) {
                set(QStringLiteral("installed"));
                return;
            }
            // 126/127: the password dialog was closed or refused.
            set(QStringLiteral("error"), code == 126 || code == 127
                                             ? tr("The administrator password was not given.")
                                             : tr("The installation failed."));
        });
    }
    set(QStringLiteral("installing"));
    m_proc->start(pkexec, args);
}

void Updater::openReleasePage() const {
    QDesktopServices::openUrl(m_pageUrl);
}

void Updater::restart() {
    if (m_state != QLatin1String("installed"))
        return;
    QProcess::startDetached(QCoreApplication::applicationFilePath(), {});
    QCoreApplication::quit();
}
