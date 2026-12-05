#!/usr/bin/env zsh

source ~/.env/RMPC_DEFAULT_ART_DIR &>/dev/null
source ~/.env/USR_MUSIC_DIR &>/dev/null
export MUSDIR="${USR_MUSIC_DIR:-$XDG_MUSIC_DIR}"

MID=$(mpc current -f %id%)
LOCK_FILE="/tmp/rmpc-change-$MID.lock"
exec {lock_fd}>"$LOCK_FILE"
flock -n "$lock_fd" || exit 0

whence -p magick &>/dev/null && magick "$(shuf -n 1 -e $RMPC_DEFAULT_ART_DIR/*)" -gravity center -crop 1:1+0+0 +repage ~/.config/rmpc/default.png &

whence -p exiftool &>/dev/null && exiftool -Picture -b "$MUSDIR/$(mpc current -f %file%)" > /tmp/cover.jpg && notify-send -t 2000 -u low -e -i /tmp/cover.jpg "$(mpc current -f %title%)" "$(mpc current -f %artist%)"

exec {lock_fd}>&-
rm "$LOCK_FILE" &>/dev/null
