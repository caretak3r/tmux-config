#!/bin/sh
# Reactive catchphrases for the adventure status bar: events beat the 6 s rotation.
# The same 1 s tick keeps the day/night sky options current (@ad_a, @at_c, by hour)
# and leaves $TMPDIR/tmux-ooo-say for the stage: bubble phrase + active window index.
# args: zoomed flag, sync flag, bells ('' = quiet), window index, session, window name
S="${TMPDIR:-/tmp}/tmux-ooo-say"
zoom=$1 sync=$2 bells=$3 win=$4 k="$5:$4" name=$6
d=$(date '+%s %H'); t=${d% *}; h=${d#* }

case $h in
0[5-7]) p=dawn a='#f7a07b' c='@at_w' ;;
0[89] | 1[0-6]) p=day a='#4fa3e0' c='@at_w' ;;
1[7-9]) p=dusk a='#b48ee8' c='@at_n' ;;
*) p=night a='#f7b32b' c='@at_n' ;;
esac

# state: hour phase, a live one-shot phrase, last zoom + name per window (w lines)
op= shot= oz= on= others=
if [ -f "$S" ]; then
	while IFS= read -r l; do
		case $l in
		phase\ *) op=${l#phase } ;;
		shot\ *) shot=${l#shot } ;;
		"w $k "*) l=${l#"w $k "} oz=${l%% *} on=${l#* } ;;
		w\ *) others="$others$l
" ;;
		esac
	done < "$S"
else
	shot="$((t + 4)) What time is it?" # theme switched in (the conf clears the file)
fi

# sky options move only on an hour-phase flip, so one tmux call per day part
[ "$op" = "$p" ] || tmux set -g @ad_a "$a" \; set -gF @at_c "#{$c}"

[ -n "$on" ] && [ "$on" != "$name" ] && shot="$((t + 4)) Mathematical!"
[ "$zoom" = 1 ] && [ "$oz" = 0 ] && shot="$((t + 4)) Shmowzow!"
[ -n "$shot" ] && [ "${shot%% *}" -le "$t" ] && shot=

cpu=$(awk '/^hist/ { print $NF }' "${TMPDIR:-/tmp}/tmux-hud.state" 2>/dev/null)
if [ -n "$shot" ]; then say=${shot#* }
elif [ -n "$bells" ]; then say='Oh my glob!'
elif [ "$sync" = 1 ]; then say='Algebraic!'
elif [ "${cpu:-0}" -ge 80 ]; then say='Oh my glob!!'
else say=; fi

{
	echo "phase $p"
	[ -n "$shot" ] && echo "shot $shot"
	printf '%s' "$others"
	printf 'w %s %s %s\n' "$k" "$zoom" "$name"
	printf 'say %s\nwin %s\n' "$say" "$win"
} > "$S.$$" && mv -f "$S.$$" "$S"

if [ -n "$say" ]; then
	printf '#[fg=#fff5d6 bold]%s#[nobold]' "$say"
else
	# the old 6 s rotation (anim.sh cycle, inlined to spare a process)
	set -- 'Mathematical!' 'Algebraic!' 'Oh my glob!' 'What time is it?' 'Rhombus!' 'Shmowzow!' 'Lumpin!' 'Bacon pancakes!' 'Flipping heck!'
	eval "say=\${$((t / 6 % $# + 1))}"
	printf '%s' "$say"
fi
