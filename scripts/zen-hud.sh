#!/bin/sh
# zen calm-gate (themes/zen.conf @info_sys): hud.sh still runs every second so
# its state file and @alarm stay fresh while the strip is hidden. Full strip
# while the prefix is held ($1) or @alarm names a hot metric; otherwise one
# dot coloured by the worst of CPU/MEM, fixed width so the row never jumps.
# shortcut: the dot ignores disk/load in its warn band, @alarm reveals the
# strip at disk 90/load>ncpu anyway; add them if that gap ever matters.
STATE="${TMPDIR:-/tmp}/tmux-hud.state"
out=$(~/.config/tmux/scripts/hud.sh pal 6c6c8a b8b4a0 3c3c4e e46876)
eval "$(awk '$1 == "alarm" { print "a=" $2 } $1 == "hist" { print "cpu=" $NF }' "$STATE")"
if [ "$1" = 1 ] || [ -n "$a" ]; then
	printf '%s' "$out"
	exit 0
fi
w=$((100 - $(sysctl -n kern.memorystatus_level)))
[ "${cpu:-0}" -gt "$w" ] && w=$cpu
c=3c3c4e
[ "$w" -ge 50 ] && c=e6c384
[ "$w" -ge 80 ] && c=e46876
printf '#[fg=#%s]● ' "$c"
