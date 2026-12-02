# Obsidian installation and recovery design

Status: development scaffold; no bootable installer or destructive installation command exists.

The proposed GPT layout is in installer/layout.json. A and B are independent system slots; recovery is separate; user data is intended to use LUKS2. The EFI partition is not encrypted. The 32 GiB minimum is provisional.

Read-only inspection: sh installer/inspect-disks.sh
Prerequisite checks: sh installer/preflight.sh
Recovery diagnostics: sh recovery/diagnostics.sh

Before enabling writes, implement stable disk identity selection, exclusion of the running boot medium and mounted disks, explicit confirmation, capacity checks, verified image manifests, and interruption recovery. Test on disposable virtual disks first.

Updates must verify a signed manifest and image digest before writing an inactive slot. Boot selection, boot attempt counters, health confirmation and rollback require a real bootloader integration. Never claim rollback or encryption is active until tested. Keep signing private keys outside the repository. Recovery must not automatically unlock encrypted data or upload diagnostics.
