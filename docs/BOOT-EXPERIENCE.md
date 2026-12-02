# Experimental graphical startup

The graphics package installs S95obsidian for BusyBox init. Startup is opt-in via obsidian.graphics=1 on the kernel command line. It attempts to launch Weston as obby on VT2; console access remains available. Logs: /var/log/obsidian-session.log.

This is a development experiment, not a display manager or authentication boundary. VT access, openvt/su availability, DRM, seat permissions, process supervision and Weston autolaunch must be tested. Automatic login is not appropriate for production. The stop action is intentionally not implemented.

Use OBSIDIAN_AUTOSTART=1 bash scripts/run-graphics.sh to request startup in QEMU. Without the variable, boot to the console. Original Clover Splash artwork is shown in the shell, not yet in a pre-desktop boot splash.
