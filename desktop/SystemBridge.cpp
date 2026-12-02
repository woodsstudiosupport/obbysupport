#include "SystemBridge.h"
#include <QFile>
#include <QStorageInfo>
#include <QSysInfo>
#include <QNetworkInterface>
#include <QProcess>
#include <QStandardPaths>
#include <QRegularExpression>
QVariantMap SystemBridge::snapshot() const {
    QVariantMap out{{"hostname",QSysInfo::machineHostName()},{"kernel",QSysInfo::kernelVersion()},{"architecture",QSysInfo::currentCpuArchitecture()}};
    QStorageInfo disk("/");
    out["diskTotal"]=disk.isValid() && disk.isReady() ? disk.bytesTotal() : -1;
    out["diskAvailable"]=disk.isValid() && disk.isReady() ? disk.bytesAvailable() : -1;
    QFile f("/proc/meminfo");
    if(f.open(QIODevice::ReadOnly)) {
        while(!f.atEnd()) {
            const QString line=QString::fromUtf8(f.readLine());
            const auto m=QRegularExpression("^(MemTotal|MemAvailable):\\s+(\\d+)").match(line);
            if(m.hasMatch()) out[m.captured(1)]=m.captured(2).toLongLong()*1024;
        }
    }
    return out;
}
QVariantList SystemBridge::networks() const {
    QVariantList out;
    for(const auto &n:QNetworkInterface::allInterfaces()) {
        if(n.flags().testFlag(QNetworkInterface::IsLoopBack)) continue;
        out.append(QVariantMap{{"name",n.name()},{"up",n.flags().testFlag(QNetworkInterface::IsUp)},{"running",n.flags().testFlag(QNetworkInterface::IsRunning)}});
    }
    return out;
}
bool SystemBridge::launch(const QString &id) {
    const QMap<QString,QStringList> allowed{{"terminal",{"foot","weston-terminal","xterm"}},{"files",{"thunar","pcmanfm","dolphin"}},{"browser",{"firefox","chromium"}}};
    for(const auto &name:allowed.value(id)) {
        const auto path=QStandardPaths::findExecutable(name);
        if(!path.isEmpty() && QProcess::startDetached(path,QStringList{})) return true;
    }
    return false;
}
