#include "SystemBridge.h"
#include <QFile>
#include <QDir>
#include <QMap>
#include <QGuiApplication>
#include <QScreen>

static QString readValue(const QString &path) {
    QFile f(path);
    return f.open(QIODevice::ReadOnly) ? QString::fromUtf8(f.readAll()).trimmed() : QString();
}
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
    QVariantList batteries;
    QDir supplies("/sys/class/power_supply");
    for (const auto &name : supplies.entryList(QDir::Dirs | QDir::NoDotAndDotDot)) {
        const auto base = supplies.filePath(name) + "/";
        if (readValue(base + "type") != "Battery") continue;
        bool ok = false;
        int capacity = readValue(base + "capacity").toInt(&ok);
        batteries.append(QVariantMap{{"name",name},{"capacity",ok && capacity >= 0 && capacity <= 100 ? capacity : -1},{"status",readValue(base + "status")}});
    }
    out["batteries"] = batteries;
    QVariantList temperatures;
    QDir thermal("/sys/class/thermal");
    for (const auto &name : thermal.entryList({"thermal_zone*"}, QDir::Dirs)) {
        const auto base = thermal.filePath(name) + "/";
        bool ok = false;
        double value = readValue(base + "temp").toDouble(&ok);
        if (ok) temperatures.append(QVariantMap{{"name",readValue(base + "type")},{"celsius",value / 1000.0}});
    }
    out["temperatures"] = temperatures;
    QVariantList displays;
    for (auto *screen : QGuiApplication::screens()) {
        displays.append(QVariantMap{{"name",screen->name()},{"width",screen->size().width()},{"height",screen->size().height()},{"refresh",screen->refreshRate()}});
    }
    out["displays"] = displays;
    QVariantList volumes;
    for (const auto &volume : QStorageInfo::mountedVolumes()) {
        if (!volume.isValid() || !volume.isReady()) continue;
        volumes.append(QVariantMap{{"path",volume.rootPath()},{"total",volume.bytesTotal()},{"available",volume.bytesAvailable()}});
    }
    out["volumes"] = volumes;
    QVariantList audio;
    QDir sound("/sys/class/sound");
    for (const auto &name : sound.entryList({"card*"}, QDir::Dirs)) {
        audio.append(QVariantMap{{"name",name},{"id",readValue(sound.filePath(name)+"/id")}});
    }
    out["audioCards"] = audio;
    out["sleepModes"] = readValue("/sys/power/state");
    return out;
}
QVariantList SystemBridge::networks() const {
    QVariantList out;
    for(const auto &n:QNetworkInterface::allInterfaces()) {
        if(n.flags().testFlag(QNetworkInterface::IsLoopBack)) continue;
        QStringList addresses;
        for (const auto &entry : n.addressEntries()) addresses.append(entry.ip().toString());
        out.append(QVariantMap{{"addresses",addresses},{"mtu",n.maximumTransmissionUnit()},{"name",n.name()},{"up",n.flags().testFlag(QNetworkInterface::IsUp)},{"running",n.flags().testFlag(QNetworkInterface::IsRunning)}});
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

#include <QFileInfo>
QString SystemBridge::fileAction(const QString &action, const QUrl &source, const QUrl &destination, const QString &name) {
    if (!source.isLocalFile()) return "Select a local file or folder.";
    const QString src = source.toLocalFile();
    QFileInfo info(src);
    if (action == "delete") {
        if (info.isSymLink() || info.isFile()) return QFile::remove(src) ? QString() : "Could not delete file.";
        if (info.isDir() && src != "/" && QDir().rmdir(src)) return {};
        return "Only empty folders can be deleted.";
    }
    if (action == "copy" || action == "move") {
        if (!destination.isLocalFile() || !QFileInfo(destination.toLocalFile()).isDir() || !info.isFile() || info.isSymLink()) return "Select a regular file and destination folder.";
        const QString target = QDir(destination.toLocalFile()).filePath(info.fileName());
        if (QFileInfo::exists(target) || QFileInfo(target).isSymLink()) return "Destination already exists.";
        bool ok = action == "copy" ? QFile::copy(src,target) : QFile::rename(src,target);
        return ok ? QString() : "Operation failed.";
    }
    if (name.isEmpty() || name == "." || name == ".." || name.contains('/') || name.contains(QChar(0))) return "Invalid name.";
    if (action == "folder") return QDir(src).mkdir(name) ? QString() : "Could not create folder.";
    if (action == "file") {
        QFile file(QDir(src).filePath(name));
        return file.open(QIODevice::WriteOnly | QIODevice::NewOnly) ? QString() : "Could not create file.";
    }
    if (action == "rename" && src != "/") {
        const QString target = info.dir().filePath(name);
        if (QFileInfo::exists(target) || QFileInfo(target).isSymLink()) return "Name already exists.";
        return QDir().rename(src,target) ? QString() : "Could not rename.";
    }
    return "Unsupported operation.";
}
