#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    app.setApplicationName("Obsidian Shell");
    app.setOrganizationName("Woods Studio");
    QQuickStyle::setStyle("Basic");
    QQmlApplicationEngine engine;
    engine.loadFromModule("Obsidian", "Main");
    if (engine.rootObjects().isEmpty()) return 1;
    return app.exec();
}
