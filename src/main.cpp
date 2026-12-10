// gt1-editor: free, unofficial editor for the BOSS GT-1 (Linux, Windows, macOS).

#include <QCommandLineParser>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QIcon>
#include <QLocalServer>
#include <QLocalSocket>
#include <QQmlApplicationEngine>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQmlIncubator>
#include <QQmlContext>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QTemporaryDir>
#include <QTimer>
#include <QElapsedTimer>
#include <QFile>
#include <QUrl>
#include <memory>

#include "app/library.h"
#include "app/pedalslots.h"
#include "app/patchmodel.h"
#include "app/theme.h"
#include "app/setlist.h"
#include "app/splash.h"
#include "app/translator.h"
#include "app/updater.h"
#include "app/userpresets.h"
#include "core/gt1device.h"
#include "platform/rtmidibackend.h"

int main(int argc, char *argv[]) {
    // Dev aid: --screenshot renders offscreen, saves the window and quits, so the
    // UI can be checked without touching the desktop.
    bool screenshot = false;
    for (int i = 1; i < argc; ++i)
        screenshot = screenshot || QByteArray(argv[i]) == "--screenshot";
    if (screenshot)
        qputenv("QT_QPA_PLATFORM", "offscreen");

    QGuiApplication app(argc, argv);
    app.setApplicationName("gt1-editor");
    app.setApplicationVersion("0.5.3");

    // Matches the window to gt1-editor.desktop, so the compositor (Wayland
    // app_id) and the launcher pick up the installed icon.
    app.setDesktopFileName("gt1-editor");
    app.setWindowIcon(QIcon::fromTheme("gt1-editor"));

    QCommandLineParser cli;
    cli.addHelpOption();
    cli.addVersionOption();
    QCommandLineOption shotOption("screenshot", "Render offscreen, save a PNG and quit.", "file");
    QCommandLineOption sizeOption("size", "Window size for --screenshot, WIDTHxHEIGHT.", "size", "1342x714");
    QCommandLineOption selectOption("select", "Block to select at start (screenshots, bin/measure).", "block");
    QCommandLineOption onOption("on", "Blocks to switch on at start, comma-separated (screenshots, bin/measure).", "blocks");
    QCommandLineOption tabOption("tab", "Tab to show for --screenshot: editor, mine, presets, setlist, help, credits.", "tab");
    QCommandLineOption languageOption("language", "Interface language (en, pt-BR, fr, de, es, it) instead of the system's.", "code");
    QCommandLineOption offlineOption("offline", "Do not look for the GT-1 (reproducible screenshots).");
    QCommandLineOption setListOption("setlist", "Set list for --screenshot: comma-separated preset ids, or custom:NAME for a kept slot (not saved).", "ids");
    QCommandLineOption dialogOption("dialog", "Dialog to open for --screenshot: write, confirm, names, setlist, filter:<country>,<genre family>, help:<category>,<type>, update, pedalswitch, restore:<backup.bin>, mypresets, saveuserpreset, import:<file.tsl>.", "dialog");
    cli.addOptions({shotOption, sizeOption, selectOption, onOption, tabOption, setListOption, dialogOption, offlineOption, languageOption});
    cli.process(app);

    // One copy at a time: a second launch asks the running one to come to
    // the front and quits. Screenshot mode always runs on its own.
    const QString instanceName = QStringLiteral("gt1-editor-%1").arg(qEnvironmentVariable("USER", qEnvironmentVariable("USERNAME")));
    QLocalServer instanceServer;
    if (!cli.isSet(shotOption)) {
        QLocalSocket running;
        running.connectToServer(instanceName);
        if (running.waitForConnected(500)) {
            running.write("show\n");
            running.waitForBytesWritten(500);
            return 0;
        }
        QLocalServer::removeServer(instanceName); // left over after a crash
        instanceServer.listen(instanceName);
    }

    for (const char *font : {":/fonts/SpaceGrotesk.ttf", ":/fonts/BarlowCondensed-Medium.ttf",
                             ":/fonts/BarlowCondensed-SemiBold.ttf", ":/fonts/IBMPlexMono-Regular.ttf"})
        QFontDatabase::addApplicationFont(font);

    QQuickStyle::setStyle("Material");

    // Installed before anything is translated, and every qsTr() binding is
    // re-evaluated when the Omarchy language changes.
    // --language: a language file of our own, read like Omarchy's.
    QTemporaryDir languageDir;
    QString languageFile;
    if (cli.isSet(languageOption) && languageDir.isValid()) {
        languageFile = languageDir.filePath("language");
        QFile f(languageFile);
        if (f.open(QIODevice::WriteOnly))
            f.write(cli.value(languageOption).toUtf8() + "\n");
    }
    Translator translator(languageFile);
    app.installTranslator(&translator);

    Theme theme;

    // Shown at once while the interface loads (a few seconds on older
    // machines); not in screenshot mode.
    std::unique_ptr<Splash> splash;
    if (!cli.isSet(shotOption)) {
        splash = std::make_unique<Splash>(QCoreApplication::translate("main", "GT-1 Editor is loading…"), QColor(theme.accent()));
        splash->showNow();
    }
    RtMidiBackend midi;
    Gt1Device device(&midi);
    PatchModel patch;
    PedalSlots pedal(&device, &patch);
    Library library;
    // Screenshots show a given list and never touch the saved one.
    SetList setList(cli.isSet(setListOption) ? QString() : SetList::defaultFile());
    for (const QString &id : cli.value(setListOption).split(',', Qt::SkipEmptyParts))
        SetList::isCustom(id) ? setList.addCustom(SetList::customName(id)) : setList.add(id);
    // The owner's own presets; screenshots keep them in memory, like the set list.
    UserPresets userPresets(&patch, cli.isSet(shotOption) ? QString() : UserPresets::defaultFile());
    library.setLanguage(translator.language());
    QObject::connect(&translator, &Translator::changed, &library, [&] { library.setLanguage(translator.language()); });

    // Before the engine, so it outlives the QML that reads it.
    Updater updater;

    // Help cards draw a type with its own preview patch.
    qmlRegisterType<PatchModel>("Gt1Editor", 1, 0, "PatchModel");

    QQmlApplicationEngine engine;
    QObject::connect(&translator, &Translator::changed, &engine, &QQmlEngine::retranslate);
    engine.rootContext()->setContextProperty("translator", &translator);
    engine.rootContext()->setContextProperty("theme", &theme);
    engine.rootContext()->setContextProperty("device", &device);
    engine.rootContext()->setContextProperty("patch", &patch);
    engine.rootContext()->setContextProperty("library", &library);
    engine.rootContext()->setContextProperty("pedal", &pedal);
    engine.rootContext()->setContextProperty("setList", &setList);
    engine.rootContext()->setContextProperty("userPresets", &userPresets);
    engine.rootContext()->setContextProperty("updater", &updater);
    engine.rootContext()->setContextProperty("screenshotMode", screenshot);

    // The interface is built in slices instead of at one go (engine.load), so
    // the splash keeps animating: the QML is compiled off the main thread, the
    // window is made (hidden), then this loop drives the building of the pages
    // ~12 ms at a time (PageLoader is asynchronous). The window shows only once
    // everything is built.
    QQmlIncubationController incubation;
    engine.setIncubationController(&incubation);
    QQmlComponent component(&engine, QUrl("qrc:/qml/Main.qml"), QQmlComponent::Asynchronous);
    {
        // Wakes the wait below: with no splash (screenshots) nothing else does,
        // and on Windows it then slept past the end of the loading for good.
        QTimer wake;
        wake.start(10);
        while (component.isLoading())
            QCoreApplication::processEvents(QEventLoop::WaitForMoreEvents);
    }
    std::unique_ptr<QObject> root(component.isReady() ? component.createWithInitialProperties({{"visible", false}}) : nullptr);
    auto *window = qobject_cast<QQuickWindow *>(root.get());
    if (!window) {
        for (const QQmlError &error : component.errors())
            qWarning().noquote() << error.toString();
        return 1;
    }
    while (incubation.incubatingObjectCount() > 0) {
        incubation.incubateFor(12);
        QCoreApplication::processEvents();
    }
    // From now on, anything built later is spliced between the window's frames.
    engine.setIncubationController(window->incubationController());
    window->setVisible(true);
    {
        QObject::connect(&instanceServer, &QLocalServer::newConnection, window, [&instanceServer, window] {
            while (QLocalSocket *other = instanceServer.nextPendingConnection())
                QObject::connect(other, &QLocalSocket::disconnected, other, &QObject::deleteLater);
            if (window->visibility() == QWindow::Minimized)
                window->showNormal();
            window->show();
            window->raise();
            window->requestActivate();
            window->alert(0);
        });
    }
    if (splash) {
        // Every page is built before the window shows (see PageLoader), and its
        // first frames still paint them all. The splash stays in front until
        // the interface is settled: 300 ms in a row without the event loop
        // stalling, or 6 s at most.
        QObject::connect(window, &QQuickWindow::frameSwapped, splash.get(), [&splash] {
            auto *settle = new QTimer(splash.get());
            settle->setInterval(15);
            auto clock = std::make_shared<QElapsedTimer>();
            auto calm = std::make_shared<QElapsedTimer>();
            auto last = std::make_shared<qint64>(0);
            clock->start();
            calm->start();
            QObject::connect(settle, &QTimer::timeout, splash.get(), [&splash, clock, calm, last] {
                const qint64 now = clock->elapsed();
                if (now - *last > 60)
                    calm->restart();
                *last = now;
                if (calm->elapsed() >= 300 || now >= 6000)
                    QTimer::singleShot(0, [&splash] { splash.reset(); });
            });
            settle->start();
        }, Qt::SingleShotConnection);
    }
    if (!cli.isSet(offlineOption))
        device.start();

    if (cli.isSet(selectOption))
        patch.select(cli.value(selectOption));
    for (const QString &id : cli.value(onOption).split(',', Qt::SkipEmptyParts))
        if (!patch.isOn(id))
            patch.toggle(id);

    if (cli.isSet(shotOption)) {
        const auto size = cli.value(sizeOption).split('x');
        if (size.size() == 2)
            window->resize(size[0].toInt(), size[1].toInt());
        if (cli.isSet(tabOption))
            window->setProperty("tab", cli.value(tabOption));
        if (cli.isSet(dialogOption))
            QTimer::singleShot(1500, window, [window, d = cli.value(dialogOption)] { window->setProperty("dialog", d); });
        const QString file = cli.value(shotOption);
        QTimer::singleShot(2500, window, [window, file] {
            window->grabWindow().save(file);
            QCoreApplication::quit();
        });
    }

    return app.exec();
}
