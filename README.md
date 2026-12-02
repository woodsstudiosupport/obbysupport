# Clover Splash Obsidian

**Woods Studio · Obsidian Developer Preview 0.1.0**

Clover Splash Obsidian is a Linux-based operating system under development. This repository contains the beginning of a reproducible Buildroot-based x86-64 system, a native desktop design roadmap, and automated validation.

## Status

**Developer preview — not yet a tested bootable release.** Do not install on a production disk. The initial target is a QEMU virtual machine.

- Linux system: Buildroot, pinned to **2026.05.1**
- Initial build target: x86-64 virtual machine (BIOS/QEMU baseline)
- Later targets: UEFI, native Qt6/QML E3 desktop, Wayland, Clover Store, encryption and A/B recovery
- Build artifacts are generated locally; this repository does **not** contain a precompiled ISO.

## Quick start (Ubuntu / WSL2)

Install host tools:

```bash
sudo apt-get update
sudo apt-get install -y build-essential git wget curl cpio unzip rsync file bc bzip2 gzip perl python3 tar xz-utils patch sed make gcc g++ libncurses-dev
```

Then build:

```bash
bash scripts/build.sh
```

Outputs appear in `work/output-console/images/`. The first milestone is a serial-console boot to the Obsidian login prompt, **not** the final graphics shell. To test in QEMU after building:

```bash
bash scripts/run-qemu.sh
```

See `docs/ROADMAP.md` for the implementation plan and honest completion criteria.

## Architecture

- `board/obsidian/x86_64/` — baseline Buildroot configuration, OS identification and filesystem overlay
- `scripts/` — reproducible build and QEMU runner
- `desktop/` — E3 native desktop work (later milestone)
- `docs/` — milestone tracking and technical decisions
- `.github/workflows/` — automated source checks

## Safety

This repository does not include a disk installer. Encryption, signed updates and recovery are **planned**, not implemented. Virtual-machine testing is required before hardware testing.

© Woods Studio. Third-party components retain their own licenses.

### Experimental graphical profile

Run `PROFILE=graphics bash scripts/build.sh` to attempt the separate graphical build. Its configuration is provisional; graphical startup is not yet wired into init. The default console profile remains supported by the existing QEMU launcher. Existing output directories may require a clean rebuild when configuration changes.
