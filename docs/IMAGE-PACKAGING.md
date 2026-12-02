# Experimental image packaging
Run scripts/package-preview.sh after a successful Buildroot build to archive the kernel and root filesystem with checksums. This is not an installer.
The ISO script requires a complete gzip-compressed cpio live root filesystem, kernel initramfs support, GRUB EFI modules and xorriso. These prerequisites and UEFI boot are not verified. The live root filesystem is RAM-backed and does not install or partition disks. Test with OVMF before physical hardware. Checksums detect corruption, not publisher authenticity.
