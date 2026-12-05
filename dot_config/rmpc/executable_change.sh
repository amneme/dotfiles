#!/usr/bin/env zsh

source ~/.env/RMPC_DEFAULT_ART_DIR &>/dev/null
source ~/.env/USR_MUSIC_DIR &>/dev/null
export MUSDIR="${USR_MUSIC_DIR:-$XDG_MUSIC_DIR}"

MID=$(mpc current -f %id%)
LOCK_FILE="/tmp/rmpc-change-$MID-$PID.lock"
echo "$PID" > "$LOCK_FILE"
sleep .2
if ! [ $(cat /tmp/rmpc-change-$MID-*.lock) = $PID ]; then
	for f in /tmp/rmpc-change-$MID-*.lock; do
		if [ $(cat $f) -lt $PID ]; then
			sleep 1
			rm "$LOCK_FILE" &>/dev/null
			exit 0
		fi
	done
fi

whence -p magick &>/dev/null && magick "$(shuf -n 1 -e $RMPC_DEFAULT_ART_DIR/*)" -gravity center -crop 1:1+0+0 +repage ~/.config/rmpc/default.png &

whence -p exiftool &>/dev/null && exiftool -Picture -b "$MUSDIR/$(mpc current -f %file%)" > /tmp/cover.jpg && notify-send -t 2000 -u low -e -i /tmp/cover.jpg "$(mpc current -f %title%)" "$(mpc current -f %artist%)"

rm "$LOCK_FILE" &>/dev/null
