#pragma once
#include <QObject>
#include <QUrl>
#include <QVariantMap>
#include <QVariantList>
class SystemBridge : public QObject {
    Q_OBJECT
public:
    using QObject::QObject;
    Q_INVOKABLE QVariantMap snapshot() const;
    Q_INVOKABLE QVariantList networks() const;
    Q_INVOKABLE QString fileAction(const QString &action, const QUrl &source, const QUrl &destination, const QString &name);
    Q_INVOKABLE bool launch(const QString &id);
};
