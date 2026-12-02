#!/bin/sh
# Nix profiles can leak a glibc/wayland LD_LIBRARY_PATH into the whole X
# session.  It breaks system binaries (vulkaninfo, flatpak, picom, PPD) by
# loading Nix glibc against the system libc.  Nix dev shells set their own
# environment, so keep the session clean.
unset LD_LIBRARY_PATH LD_PRELOAD
xrdb -merge ~/.xresources
. ~/.xprofile &

exec dbus-launch hana
# exec dbus-launch dwm
#exec dbus-launch --exit-with-session i3
#exec dbus-launch --exit-with-session awesome
#exec dbus-launch --exit-with-session bspwm
#exec dbus-launch --sh-syntax --exit-with-session leftwm
#exec dbus-launch --sh-syntax --exit-with-session icewm
#exec dbus-launch --sh-syntax --exit-with-session awesome
#exec dbus-launch --sh-syntax --exit-with-session nichtwm
