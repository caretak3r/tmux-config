#!/bin/sh
# fzf tree jumper: every session → its windows → their panes, one list-panes
# call, with a live preview of the highlighted target. Theme colours come from
# @fzf_colors (default in themes/_base.conf).
colors=$(tmux show -gqv @fzf_colors)
target=$(tmux list-panes -a -F '#{session_name}	#{window_index}	#{window_name}	#{pane_index}	#{pane_current_command}	#{b:pane_current_path}' |
	awk -F '	' '{
		if ($1 != s) { s = $1; w = ""; printf "%s\t\033[1m%s\033[0m\n", s, s }
		if ($2 != w) { w = $2; printf "%s:%s\t  %s %s\n", s, w, w, $3 }
		printf "%s:%s.%s\t    %s %s %s\n", s, w, $4, $4, $5, $6
	}' |
	fzf --ansi --reverse --delimiter='\t' --with-nth=2 --prompt='jump ❯ ' \
		${colors:+--color="$colors"} \
		--preview 'tmux capture-pane -ep -t {1}' --preview-window=right,60% |
	cut -f1)
[ -n "$target" ] && tmux switch-client -t "$target"
