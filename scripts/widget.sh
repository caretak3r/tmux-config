#!/bin/sh
# Theme widget pane: a theme names its floating-pane command in @widget_cmd
# (themes/_base.conf unsets it before each theme; <prefix> A toggles it).
#   widget.sh toggle   open/close the active theme's widget in this window
#   widget.sh sync     close widget panes left open by another theme
# Panes are titled widget:<theme>, so sync can tell whose widget survives.

theme=$(basename "$(readlink "$HOME/.config/tmux/themes/current.conf")" .conf)

case "$1" in
toggle)
	p=$(tmux list-panes -F '#{pane_id} #{pane_title}' | awk '$2 ~ /^widget:/ { print $1; exit }')
	if [ -n "$p" ]; then
		tmux kill-pane -t "$p"
	elif cmd=$(tmux show -gqv @widget_cmd) && [ -n "$cmd" ]; then
		# float along the bottom edge; the heavy border takes 2 of the 11 rows
		tmux new-pane -d -A -B heavy -x 100% -y 11 -X 0 -Y '#{e|-:#{window_height},11}' -T "widget:$theme" "$cmd"
	else
		tmux display 'this theme has no widget'
	fi
	;;
sync)
	for p in $(tmux list-panes -a -F '#{pane_id} #{pane_title}' |
		awk -v t="widget:$theme" '$2 ~ /^widget:/ && $2 != t { print $1 }'); do
		tmux kill-pane -t "$p"
	done
	;;
esac
