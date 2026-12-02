# Obsidian 1.0 developer preview release gates

All gates start unverified. Source commits are not release binaries.

- [ ] Run source checks locally.
- [ ] Verify Buildroot archive version and trusted checksum.
- [ ] Compile console profile and boot to login in QEMU.
- [ ] Resolve Qt6, EGL, DRM, Wayland and Weston configuration dependencies.
- [ ] Compile graphical profile and verify installed session files.
- [ ] Create an unprivileged graphical user and configure seat access.
- [ ] Start Weston and verify E3 shell, Files, Settings and Store.
- [ ] Configure and test automatic graphical session startup.
- [ ] Test network failure, absent sensors and persistent settings.
- [ ] Test signed update verifier against valid and tampered fixtures.
- [ ] Publish only verified artifacts with hashes and known limitations.

The graphical QEMU launcher uses temporary disk changes by default. UEFI installation, encryption and A/B rollback are separate gates for an installable release.
