#!/bin/sh
# zen widget (<prefix> A, themes/zen.conf @widget_cmd): the info-row numbers at
# reading pace. Net rates come read-only from hud.sh's state file, which the
# status row keeps fresh every second; the rest is sampled here every 2s.
export LC_ALL=en_US.UTF-8
STATE="${TMPDIR:-/tmp}/tmux-hud.state"
d=$(printf '\033[38;2;108;108;138m') v=$(printf '\033[38;2;229;225;203m') b=$(printf '\033[38;2;126;156;216m')
gauge() { awk -v p="${1:-0}" 'BEGIN { for (i = 1; i <= 10; i++) printf("%s", i * 10 <= p + 5 ? "▰" : "▱") }'; }
human() { awk -v x="${1:-0}" 'BEGIN { split("B K M G", u, " "); i = 1; while (x >= 1024 && i < 4) { x /= 1024; i++ }; printf (x < 10 && i > 1 ? "%.1f%s" : "%d%s"), x, u[i] }'; }
ncpu=$(sysctl -n hw.ncpu)
while :; do
	cpu=$(ps -A -o %cpu= | awk -v n="$ncpu" '{ s += $1 } END { v = s / n; print int(v > 100 ? 100 : v) }')
	mem=$((100 - $(sysctl -n kern.memorystatus_level)))
	gpu=$(ioreg -r -d 1 -w 0 -c IOAccelerator 2>/dev/null | sed -n 's/.*"Device Utilization %"=\([0-9]*\).*/\1/p' | head -1)
	load=$(sysctl -n vm.loadavg | awk '{ print $2 }')
	disk=$(df -k / 2>/dev/null | awk 'NR == 2 && $2 > 0 { print 100 - int($4 / $2 * 100 + 0.5) }')
	set -- $(awk '$1 == "rate" { print int($2), int($3) }' "$STATE" 2>/dev/null)
	clear
	printf '\n'
	printf '   %scpu   %s%s %s%3d%%\n' "$d" "$b" "$(gauge "$cpu")" "$v" "$cpu"
	printf '   %smem   %s%s %s%3d%%\n' "$d" "$b" "$(gauge "$mem")" "$v" "$mem"
	printf '   %sgpu   %s%s %s%3d%%\n' "$d" "$b" "$(gauge "${gpu:-0}")" "$v" "${gpu:-0}"
	printf '   %sdisk  %s%s %s%3d%%%s used\n' "$d" "$b" "$(gauge "${disk:-0}")" "$v" "${disk:-0}" "$d"
	printf '\n'
	printf '   %snet   %s%s↓ %s↑%s   load %s%s%s of %s\n' "$d" "$v" "$(human "${1:-0}")" "$(human "${2:-0}")" "$d" "$v" "$load" "$d" "$ncpu"
	sleep 2
done
