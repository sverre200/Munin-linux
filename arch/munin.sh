#!/bin/sh
# Starts Munin from /opt/munin-clips, where its AppImage is unpacked.
#
# APPIMAGE tells Munin how it is started from outside: it writes this path in
# its autostart file and in the command Settings shows for the save key. This
# file isn't an AppImage, so Munin leaves its updates to the package.
export APPDIR=/opt/munin-clips
export APPIMAGE=/usr/bin/munin
exec "$APPDIR/AppRun" "$@"
