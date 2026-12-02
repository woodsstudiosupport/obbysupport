#include <QGuiApplication>
#include <QQmlContext>
#include "SystemBridge.h"
#include <QQmlApplicationEngine>
#include <QQuickStyle>
int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    app.setApplicationName("Obsidian Shell");
    app.setOrganizationName("Woods Studio");
    QQuickStyle::setStyle("Basic");
    SystemBridge bridge;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("systemBridge", &bridge);
    engine.loadFromModule("Obsidian", "Main");
    if (engine.rootObjects().isEmpty()) return 1;
    return app.exec();
}
