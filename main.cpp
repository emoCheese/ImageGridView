#include <QCoreApplication>
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // 将 assets 目录的绝对路径通过窗口属性传递给 QML
    // applicationDirPath = build/Desktop_Qt_6_9_3_GCC-Debug
    engine.setInitialProperties({
        {"assetsPath", QCoreApplication::applicationDirPath() + "/assets"}
    });

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("ImageGridViewDemo", "Main");

    return app.exec();
}
