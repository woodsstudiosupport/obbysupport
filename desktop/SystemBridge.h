#pragma once
#include <QObject>
#include <QVariantMap>
#include <QVariantList>
class SystemBridge : public QObject {
    Q_OBJECT
public:
    using QObject::QObject;
    Q_INVOKABLE QVariantMap snapshot() const;
    Q_INVOKABLE QVariantList networks() const;
    Q_INVOKABLE bool launch(const QString &id);
};
