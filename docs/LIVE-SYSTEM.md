# Experimental live environment
New graphics configurations request gzip-compressed cpio output. Existing cached Buildroot configurations must be regenerated or updated explicitly; the build script does not overwrite them. Kernel CONFIG_BLK_DEV_INITRD and CONFIG_RD_GZIP must be verified before packaging.
The live ISO boots a RAM-backed root filesystem. No installation disk is attached by the UEFI test launcher. Supply matching OVMF_CODE and OVMF_VARS paths; the variable store is copied into a temporary directory. Secure Boot is not configured.
Test console startup first, then the experimental graphical entry. Verify login, memory availability, original icons, session logs and absence of disk writes. Changes are lost at shutdown. No boot has been verified.
