#!/bin/sh
# Prose voice for the info row's net half (rosepine): the same facts as
# _info.conf's default segment — LAN/Wi-Fi/WAN IPs and the root disk — as
# lowercase words joined by middle dots, no glyphs. "wan" as $1 shows the
# public IP; the theme passes it only while @show-wan-ip is on (same gate
# as _base.conf's @wan, so C-a N still hides it).
# net-ip.sh lan costs ~120ms scanning interfaces, so it runs alongside the
# cheap lookups: this script adds no wall time over the stock segment.
w=${1:-}
S=$(dirname "$0")
T="${TMPDIR:-/tmp}/tmux-rosepine-lan.$$"
"$S/net-ip.sh" lan >"$T" &
set --
ip=$("$S/net-ip.sh" wifi); [ -n "$ip" ] && set -- "$@" "wifi #[fg=#9ccfd8]${ip##* }"
if [ "$w" = wan ]; then
	ip=$("$S/public-ip.sh"); [ -n "$ip" ] && set -- "$@" "wan #[fg=#f6c177]${ip##* }"
fi
set -- "$@" "$(df -k / 2>/dev/null | awk 'NR == 2 && $2 > 0 {
	b = $4 * 1024; split("b kb mb gb tb pb", u, " "); i = 1
	while (b >= 1000 && i < 6) { b /= 1000; i++ }
	printf (b >= 10 || i == 1) ? "#[fg=#908caa]%.0f%s free" : "#[fg=#908caa]%.1f%s free", b, u[i] }')"
wait
ip=$(cat "$T" 2>/dev/null; rm -f "$T"); [ -n "$ip" ] && set -- "lan #[fg=#31748f]${ip##* }" "$@"
sep=
for f; do printf '%s#[fg=#6e6a86]%s' "$sep" "$f"; sep=' #[fg=#403d52]· '; done
