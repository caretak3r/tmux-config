#!/bin/sh
# rosepine's right side: a single prose dateline; the battery joins only when
# it matters — below 25% — in love. Printed here, not in the theme's
# status-right, because a literal "," cannot survive oh-my-tmux's subsection
# splitter and % would be eaten by strftime.
# pmset costs ~60ms, so the battery state is cached for a minute ("ok" = fine).
C="${TMPDIR:-/tmp}/tmux-rosepine-batt"
if [ -s "$C" ] && [ -z "$(find "$C" -mmin +1 2>/dev/null)" ]; then
	b=$(cat "$C")
else
	b=$(pmset -g batt 2>/dev/null | awk -F '[\t ;%]+' '/InternalBattery/ {
		if ($4 + 0 < 25) printf "#[fg=#eb6f92]battery %d #[fg=#403d52]· #[fg=#908caa]", $4 }')
	printf '%s' "${b:-ok}" >"$C"
fi
[ "$b" = ok ] || printf '%s' "$b"
date '+%A, %-d %B · %H:%M'
