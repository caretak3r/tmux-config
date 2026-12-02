#!/bin/sh
# Fizz strip for the bubbles theme, keyed to the epoch second (status-interval 1).
# Each cell hashes k = x - t, so a bubble keeps one k while it drifts right one
# cell a second: same colour and phase along the whole ride. It grows ∘ ○ ◯,
# pops to ✶ once, then the slot stays empty until the phase wraps.
#   bubbles-fizz.sh [width]

# tmux jobs may run without a UTF-8 locale; awk then counts bytes instead of characters.
export LC_ALL=en_US.UTF-8
awk -v t="$(date +%s)" -v w="${1:-14}" '
function r(x) { x = sin(x) * 43758.5453; return x < 0 ? int(x) - x : x - int(x) }
BEGIN {
	split("f5c2e7 cba6f7 89b4fa 94e2d5 f9e2af a6e3a1", c, " ")
	split("∘ ○ ◯", g, " ")
	for (i = 0; i < w; i++) {
		k = i - t
		if (r(k * 12.9898) > 0.55) { printf " "; continue }
		a = (t + int(r(k * 7.137) * 16)) % 16
		if (a < 9) printf "#[fg=#%s]%s", c[int(r(k * 39.346) * 6) + 1], g[int(a / 3) + 1]
		else if (a == 9) printf "#[fg=#f5e0dc]✶"
		else printf " "
	}
}'
