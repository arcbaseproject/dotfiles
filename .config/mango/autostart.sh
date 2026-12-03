#!/bin/sh
# Mango session startup (run once via exec_once in config.conf).
# greetd starts mango without dbus-run-session, so start the session bus here.
# config.conf sets DBUS_SESSION_BUS_ADDRESS to this same address for mango and its apps.

export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
export DISPLAY=:0   # xwayland-satellite, started below

if [ ! -S "$XDG_RUNTIME_DIR/bus" ]; then
	dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" --fork --nopidfile
fi

# let D-Bus-activated services (portals, notifications) reach the Wayland session
dbus-update-activation-environment WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE 2>/dev/null

# Secret Service (passwords) on the session bus, same as the niri session
gnome-keyring-daemon --start --components=secrets >/dev/null 2>&1

# X11 apps: mango here has no built-in Xwayland; satellite serves DISPLAY=:0 (set in config.conf)
pgrep -x -u "$(id -u)" xwayland-satell >/dev/null || setsid -f xwayland-satellite :0 >/dev/null 2>&1

# audio: pipewire launches wireplumber and pipewire-pulse itself
pgrep -x -u "$(id -u)" pipewire >/dev/null || setsid -f pipewire >/dev/null 2>&1

# GTK: Material You theme in mango, DMS colors in niri (see the script)
"$HOME/.local/bin/gtk-session-theme" mango

exec noctalia
