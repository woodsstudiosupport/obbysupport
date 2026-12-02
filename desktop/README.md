# Obsidian E3 native shell

Initial Qt 6.5+ / QML fullscreen shell. The dock, clock and panel navigation are implemented; system services and application launching are not yet connected.

Build on a Linux host with Qt Quick and Quick Controls development packages:

    cmake -S desktop -B desktop-build
    cmake --build desktop-build
    ./desktop-build/obsidian-shell

Run in a graphical session. Wayland compositor startup and Buildroot packaging are separate pending milestones. This is not a complete desktop environment.
