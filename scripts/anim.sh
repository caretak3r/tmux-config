#!/bin/sh
# Status-line animation frames keyed to the epoch second (status-interval 1).
# Colours are hex without '#' (tmux would read '#x' inside #() as a format);
# train also takes a tmux theme colour name (themeblue) for light/dark terminals.
#   anim.sh scan <width> <hot> <dim>    KITT scanner bouncing across <width> cells
#   anim.sh pulse <on> <off> [glyph]    glyph alternating between two colours
#   anim.sh spin <colour>               braille spinner
#   anim.sh train <width> <colour>      logic-analyzer square wave scrolling left
#   anim.sh rainbow <text> <colours..>  text with a colour band sliding through it
#   anim.sh cycle <secs> <items..>      show the next item every <secs> seconds
#   anim.sh stars <width> <hi> <mid> <lo> <comet> [cols]  twinkling starfield with comets; busier as hud load rises, [cols] (client width) sizes the field
#   anim.sh moon <colour> [cols]        real lunar phase; clients of [cols] >= 190 add the illuminated %

# tmux jobs may run without a UTF-8 locale; awk then counts bytes instead of characters.
# Multibyte sprites live in ooo.pl instead: this awk mangles them even with the locale set.
export LC_ALL=en_US.UTF-8
t=$(date +%s)
case "$1" in
scan)
	awk -v t="$t" -v w="${2:-8}" -v hot="$3" -v dim="$4" 'BEGIN {
		p = t % (2 * w - 2); if (p >= w) p = 2 * w - 2 - p
		split("█ ▓ ▒", shade, " ")
		for (i = 0; i < w; i++) {
			d = i - p; if (d < 0) d = -d
			printf "#[fg=#%s]%s", (d < 2 ? hot : dim), (d < 3 ? shade[d + 1] : "░")
		}
	}'
	;;
pulse)
	[ $((t % 2)) -eq 0 ] && c=$2 || c=$3
	printf '#[fg=#%s]%s' "$c" "${4:-●}"
	;;
spin)
	set -- "$2" ⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏
	c=$1; shift
	eval "f=\${$((t % 10 + 1))}"
	printf '#[fg=#%s]%s' "$c" "$f"
	;;
train)
	awk -v t="$t" -v w="${2:-16}" -v c="$3" 'BEGIN {
		p = "0011010001110100101100011010"; n = length(p)
		printf "#[fg=%s]", (c ~ /^theme/ ? c : "#" c)
		for (i = 0; i < w; i++) printf "%s", (substr(p, (t + i) % n + 1, 1) == "1" ? "⎺" : "⎽")
	}'
	;;
stars)
	# per-cell randomness is the shader hash fract(sin(x) * 43758.5453): a fixed
	# sky per cell (x = i), a fresh brightness every second (x = i + t). Bright
	# stars flare to ✦ and empty sky sparkles now and then. The status line redraws
	# once a second, so the comet moves 3 cells a frame with a 4-cell tail.
	# The machine is the weather: the latest hud.sh sample (hist = CPU %, neth =
	# net level 0-4) densifies the sky and flares with CPU and brings the comet
	# back sooner with net; no sample reads as idle. cols/8 (12..40) sizes the field.
	awk -v t="$t" -v w="${2:-16}" -v hi="$3" -v mid="$4" -v lo="$5" -v com="$6" -v cw="${7:-0}" \
		-v state="${TMPDIR:-/tmp}/tmux-hud.state" '
	function r(x) { x = sin(x) * 43758.5453; return x < 0 ? int(x) - x : x - int(x) }
	BEGIN {
		while ((getline line < state) > 0) { n = split(line, f, " "); if (f[1] == "hist") k = f[n] / 100; else if (f[1] == "neth") nk = f[n] / 4 }
		if (cw) { w = int(cw / 8); if (w < 12) w = 12; if (w > 40) w = 40 }
		split("· · · ∗ ⋆ ✦ ✧", g, " "); p = 3 * t % (2 * w - int(nk * w))
		for (i = 0; i < w; i++) {
			d = p - i
			if (d == 0) printf "#[fg=#%s]●", com
			else if (d > 0 && d < 5) printf "#[fg=#%s]%s", (d < 3 ? com : d == 3 ? mid : lo), (d < 3 ? "━" : "─")
			else if (r(i * 12.9898) < 0.4 + 0.25 * k) { b = r(i * 78.233 + t); printf "#[fg=#%s]%s", (b > 0.7 ? hi : b > 0.4 ? mid : lo), (b > 0.85 - 0.25 * k ? "✦" : g[int(r(i * 39.346) * 7) + 1]) }
			else if (r(i * 7.137 + t) > 0.94 - 0.05 * nk) printf "#[fg=#%s]✧", mid
			else printf " "
		}
	}'
	;;
moon)
	# real lunar phase: synodic age from the 2000-01-06 18:14 UTC new moon
	# (month = 2551443 s) picks one of the 28 nf-weather moon glyphs, so the
	# bar tracks the actual sky day by day; macOS sh has no \u, hence literals
	c=$2 cw=${3:-0}
	a=$(( (t - 947182440) % 2551443 ))
	set --                            
	eval "f=\${$((a * 28 / 2551443 + 1))}"
	p=; [ "$cw" -ge 190 ] && p=$(awk -v a="$a" 'BEGIN { printf " %d%%", 50 * (1 - cos(a * 6.2831853 / 2551443)) }')
	printf '#[fg=#%s]%s%s' "$c" "$f" "$p"
	;;
rainbow)
	text=$2; shift 2
	awk -v t="$t" -v s="$text" -v cols="$*" 'BEGIN {
		n = split(cols, c, " ")
		for (i = 1; i <= length(s); i++) printf "#[fg=#%s]%s", c[((i - t) % n + n) % n + 1], substr(s, i, 1)
	}'
	;;
cycle)
	p=$2; shift 2
	i=$((t / p % $# + 1))
	eval "s=\${$i}"
	printf '%s' "$s"
	;;
esac
