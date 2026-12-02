#!/bin/sh
# Status-left scope channel: a live 12-cell CPU trace using hud.sh's decay
# ladder. No signal (no state yet, or a flat idle line) falls back to the old
# KITT sweep via anim.sh scan — which is what a scope shows with no input.
S="${TMPDIR:-/tmp}/tmux-hud.state"
out=$([ -f "$S" ] && awk -v w="${1:-12}" '
$1 == "hist" { for (i = 2; i <= NF; i++) h[++n] = $i }
END {
	if (!n) exit
	from = n > w ? n - w + 1 : 1
	lo = h[from]; hi = h[from]
	for (i = from; i <= n; i++) { if (h[i] < lo) lo = h[i]; if (h[i] > hi) hi = h[i] }
	if (hi < 5) exit                                  # flat trace: no signal
	scale = hi - lo < 4 ? 4 : hi - lo                 # AC coupling, like hud.sh trace()
	split("⎽ ⎼ ─ ⎻ ⎺", g, " ")
	for (i = n - from + 1; i < w; i++) printf "#[fg=#3d2a00]⎽"
	for (i = from; i <= n; i++) {
		age = n - i
		v = int((h[i] - lo) * 4 / scale)
		printf "#[fg=#%s]%s", (age < 2 ? "ffb000" : age < 6 ? "c98a00" : age < 11 ? "6b4a00" : "3d2a00"), g[(v > 4 ? 4 : v) + 1]
	}
}' "$S")
[ -n "$out" ] && printf '%s' "$out" || exec ~/.config/tmux/scripts/anim.sh scan "${1:-12}" ffb000 3d2a00
