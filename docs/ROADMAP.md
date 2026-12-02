# Obsidian development milestones

## 0.1.0 — Linux boot baseline (IN PROGRESS)
- [x] Repository initialized and architecture documented
- [x] Buildroot/QEMU build and boot scripts added
- [ ] Linux build successfully completed on a Linux host
- [ ] QEMU serial login verified
- [ ] Build checks validated in GitHub Actions

## 0.2.0 — Graphics and native shell
- [ ] Wayland compositor starts automatically
- [ ] Qt6/QML E3 login and desktop shell
- [ ] Launcher, dock, settings and file browser

## 0.3.0 — Hardware and networking
- [ ] Wireless, Ethernet, storage, display and audio detection
- [ ] Persistent user accounts and power management

## 0.4.0 — Installer and security
- [ ] UEFI bootable installation media
- [ ] LUKS2 encryption, signed updates and A/B recovery
- [ ] Installation tested in disposable virtual disks

## 0.5.0 — Clover ecosystem
- [ ] Clover Store E3
- [ ] Clover GARD login and device integration

**Important:** An upstream QEMU defconfig is a bootstrapping tool, not a finished OS. No production disk installation is supported at 0.1.0.
