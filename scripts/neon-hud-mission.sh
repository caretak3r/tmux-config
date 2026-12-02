#!/bin/sh
# neon-hud mission clock: session age as T+H:MM:SS, fed #{session_created}.
# The printf math lives here so no '%' ever enters the strftime'd status line.
s=$(($(date +%s) - ${1:-0}))
[ "$1" ] && [ "$s" -ge 0 ] || s=0
printf 'T+%d:%02d:%02d' $((s / 3600)) $((s % 3600 / 60)) $((s % 60))
