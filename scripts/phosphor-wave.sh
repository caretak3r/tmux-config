#!/bin/sh
# Border waveform as an instrument: frequency tracks CPU, duty cycle tracks the
# net level, both from the hud state file; a slow low-duty carrier keeps the
# line alive when idle, and a recent bell (@phos_bell, set by phosphor's
# alert-bell[50] hook) injects a jumping ⎍ glitch for a few seconds.
#   phosphor-wave.sh <width> <colour-hex-or-themename> [bell-epoch]
t=$(date +%s)
S="${TMPDIR:-/tmp}/tmux-hud.state"
[ -f "$S" ] || S=/dev/null
awk -v t="$t" -v w="${1:-24}" -v c="$2" -v bell="${3:-0}" '
$1 == "hist" { cpu = $NF }
$1 == "neth" { lvl = $NF }
END {
	fg = (c ~ /^theme/ ? c : "#" c)
	per = 12 - int(cpu / 10); if (per < 3) per = 3              # busy CPU = fast wave
	duty = int(per * (lvl + 1) / 6)                             # net level 0-4 = wider highs
	if (duty < 1) duty = 1; if (duty >= per) duty = per - 1
	gp = (bell && t - bell < 4) ? t * 7 % w : -1
	printf "#[fg=%s]", fg
	for (i = 0; i < w; i++)
		if (i == gp) printf "#[fg=#ff5f00]⎍#[fg=%s]", fg
		else printf "%s", ((t + i) % per < duty ? "⎺" : "⎽")
}' "$S"
