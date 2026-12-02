# Graphical integration (0.4.0)

The external Buildroot tree defines the native shell package. It is an integration scaffold, not a validated graphical image.

Use BR2_EXTERNAL pointing to buildroot-external when configuring Buildroot. Enable Qt6 Base (including Network and GUI), Qt6 Declarative with Quick and Quick Controls, Qt6 Wayland, Weston, appropriate EGL/DRM drivers and Obsidian Shell. Confirm the selected Buildroot release exposes the required options and Qt version (6.5+).

Install board/obsidian/graphics/weston.ini to /etc/obsidian/weston.ini and start-desktop.sh to /usr/bin/obsidian-session with executable permissions. Run the session from an authorized local graphical seat with a writable private runtime directory. The launcher must not be enabled as a root boot service.

The Weston autolaunch configuration is intended to start the native shell. Verify support in the selected Weston version. The standard Weston shell is temporary; Obsidian is not yet its own compositor.

Acceptance: compile all dependencies, boot a VM with graphics, start a non-root graphical session, verify the shell and applications, then enable automatic login/session startup. Console boot remains the fallback.
