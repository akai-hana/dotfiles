#!/bin/sh
# Nix profiles can leak a glibc/wayland LD_LIBRARY_PATH into the whole X
# session.  It breaks system binaries (vulkaninfo, flatpak, picom, PPD) by
# loading Nix glibc against the system libc.  Nix dev shells set their own
# environment, so keep the session clean.
unset LD_LIBRARY_PATH LD_PRELOAD
xrdb -merge ~/.xresources
. ~/.xprofile &

# The user dinit session already owns the standard session bus at
# $XDG_RUNTIME_DIR/bus. dbus-launch would create a second, private bus for
# everything hana starts, hiding user services such as gamemoded and
# pipewire. Inherit the existing bus instead.
exec hana
# exec dbus-launch dwm
#exec dbus-launch --exit-with-session i3
#exec dbus-launch --exit-with-session awesome
#exec dbus-launch --exit-with-session bspwm
#exec dbus-launch --sh-syntax --exit-with-session leftwm
#exec dbus-launch --sh-syntax --exit-with-session icewm
#exec dbus-launch --sh-syntax --exit-with-session awesome
#exec dbus-launch --sh-syntax --exit-with-session nichtwm
