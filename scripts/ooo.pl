#!/usr/bin/perl
# Land of Ooo stage: half-block pixel art (each cell = 2 stacked pixels, 24-bit colour)
# of Finn, Jake and BMO walking over the hills, redrawn at 8 fps until the pane closes.
# A living world: the sky follows the real clock (dawn 5-7, day 8-16, dusk 17-19,
# else night), CPU sets the party's pace, memory Jake's stretch, network traffic
# launches Lady Rainicorn, and BMO mouths the active window number — state read from
# $TMPDIR/tmux-hud.state (hud.sh) and tmux-ooo-say (adventure-say.sh), never written.
# Sized for a 9-row pane (18 px). Run as the adventure theme's @widget_cmd; toggled with <prefix> A.
use strict;
use warnings;
use utf8;
use Time::HiRes qw(time sleep);
binmode STDOUT, ':encoding(UTF-8)';

my %pal = (
	W => 'ffffff', s => 'fcd2b0', k => '1d1d1d', r => 'e0464f', b => '5ab4f0', B => '2c4f9e',
	g => '3fa34d', y => 'f7b32b', Y => 'd98e1a', e => 'ffffff', o => 'ffd98a', t => '4fc3a1',
	S => 'c9f5df', R => 'e8505b', L => '4fa3e0', u => 'fff36b',
);

# sprites are left halves mirrored into full rows ('.' is transparent), so they stay symmetric
sub sym { map { $_ . reverse $_ } @_ }

# Finn: bear hat with ears, grin, blue shirt, green backpack straps
my @finn_body = sym(
	'.W...', 'WWW..', 'WWWWW', 'WWsss', 'WWsks', 'WWsss', 'WWskk', 'WWWsr',
	'.WWWW', '.gbbb', 'sgbbb', 's.bbb', '..BBB',
);
my @finn_legs = ([sym('..s..', '.kk..')], [sym('...s.', '..kk.')]);

# Jake: floppy ears, big eyes looking inward, muzzle with nose, smile, jowls
my @jake_head  = sym('...yyy', '.Yyyyy', 'Yyeeyy', 'Yyekyy', '.yyyok', '.yyooo', '.Yyokk', '..Yyoo', '..yyyy');
my @jake_blink = sym('Yyyyyy', 'Yykkyy');
my @jake_legs  = ([sym('..y.y.', '..Y.Y.')], [sym('...y.y', '...Y.Y')]);

# BMO: teal console with a screen face and yellow, red and blue buttons
my @bmo = ('tttttttt', 'tSSSSSSt', 'tSkSSkSt', 'tSSkkSSt', 'tSSSSSSt', 'tttttttt', 'tuttRtLt', 'tttttttt', '.t....t.', 'kk....kk');

my ($w, $h) = (80, 18);
my @px;

my $TMP = $ENV{TMPDIR} || '/tmp';
# machine state, re-read once a second: hud.sh's samples plus the note the theme's
# status job leaves for the stage (speech-bubble phrase + active window index)
my ($cpu, $mem, $rate, $say, $win) = (15, 44, 0, '', '');

sub machine {
	($cpu, $rate) = (15, 0);
	if (open my $f, '<', "$TMP/tmux-hud.state") {
		while (<$f>) {
			$cpu  = $1      if /^hist.* (\d+)\s*$/;
			$rate = $1 + $2 if /^rate (\S+) (\S+)/;
		}
	}
	my $lvl = `sysctl -n kern.memorystatus_level 2>/dev/null`;    # hud.state has no memory line
	$mem = defined $lvl && $lvl =~ /(\d+)/ ? 100 - $1 : 44;
	($say, $win) = ('', '');
	if (open my $f, '<', "$TMP/tmux-ooo-say") {
		while (<$f>) { $say = $1 if /^say (.+?)\s*$/; $win = $1 if /^win (\d+)/ }
	}
}

sub clear_px { @px = map { [('') x $w] } 1 .. $h }
sub dot {
	my ($x, $y, $c) = @_;
	$px[$y][$x] = $c if $x >= 0 && $x < $w && $y >= 0 && $y < $h;
}
# draw sprite rows with their bottom row on pixel line $base; mirror when facing left
sub sprite {
	my ($x, $base, $flip, @rows) = @_;
	my $top = $base - @rows + 1;
	for my $r (0 .. $#rows) {
		my $line = $flip ? reverse $rows[$r] : $rows[$r];
		my @p = split //, $line;
		for my $i (0 .. $#p) { dot($x + $i, $top + $r, $pal{$p[$i]}) if $p[$i] ne '.' }
	}
}

sub scenery {
	my ($s, $hour) = @_;
	my $ground = $h - 2;
	my $phase  = $hour >= 20 || $hour < 5 ? 'night' : $hour < 8 ? 'dawn' : $hour < 17 ? 'day' : 'dusk';
	if ($phase eq 'day') {
		# pale-blue sky, a sun, drifting clouds; the stars sit the day out
		for my $y (0 .. $ground - 1) { dot($_, $y, 'a9d9f5') for 0 .. $w - 1 }
		for my $dy (-3 .. 3) {
			for my $dx (-3 .. 3) {
				my $d = $dx * $dx + $dy * $dy;
				dot(10 + $dx, 3 + $dy, $d <= 4 ? 'fff36b' : 'f7b32b') if $d <= 9;
			}
		}
		for my $i (0 .. 2) {
			my $cx = $w - (int($s * (2 + $i) / 2) + $i * 29) % ($w + 18);
			sprite($cx, 2 + 2 * $i, 0, '.WWW..', 'WWWWWW');
		}
	} elsif ($phase ne 'night') {
		# dawn/dusk: a horizon glow under a still-dark sky
		my @g = $phase eq 'dawn' ? ('8f5a8f', 'd97b6c', 'f7a07b') : ('4a3f6b', '8f6ab8', 'd093d6');
		for my $r (0 .. 2) { dot($_, $ground - 8 + $r, $g[$r]) for 0 .. $w - 1 }
	}
	# far hills
	for my $x (0 .. $w - 1) {
		my $top = $ground - int(3 + 2 * sin(($x + 7) / 11) + sin($x / 5.3));
		dot($x, $_, '2f6b2a') for $top .. $ground - 1;
	}
	# grass with tufts swaying in the wind
	my $gust = int($s * 10) % ($w + 20) - 10;
	for my $x (0 .. $w - 1) {
		dot($x, $ground, '8ad04f');
		dot($x, $ground + 1, '5aa02c');
		dot($x, $ground - 1, abs($x - $gust) < 3 ? 'c6f68d' : '8ad04f') if ($x * 13) % 7 == 0;
	}
	# twinkling stars, thinned to a few at dawn and dusk
	if ($phase ne 'day') {
		for my $x (0 .. $w - 1) {
			next if ($x * 37 + 11) % 23;
			next if $phase ne 'night' && $x % 3;
			my $tw = (int($s * 3) + $x) % 4;
			dot($x, ($x * 7) % 4, $tw == 0 ? 'fff5d6' : $tw == 1 ? '8f84b8' : '4a3f6b');
		}
	}
}

# Lady Rainicorn: a wavy rainbow body with a white head and horn. She idles across
# every 45 s (18 s at dusk — rush hour) and busy network traffic launches her early.
my ($rc, $idle) = (undef, -99);

sub rainicorn {
	my ($s, $hour) = @_;
	if (!defined $rc) {
		my $gap = $hour >= 17 && $hour < 20 ? 18 : 45;
		return unless $s - $idle > $gap || $rate > 102400;
		$rc = $s;
	}
	my $head = $w - int(($s - $rc) * 14);
	if ($head <= -30) { ($rc, $idle) = (undef, $s); return }
	my @rb = qw(ff5f5f f7b32b fff36b 8ad04f 4fa3e0 b48ee8);
	for my $i (0 .. 21) {
		my $yy = int(1 + sin(($head + $i) / 4));
		dot($head + $i, $yy + $_, $rb[$_]) for 0 .. 5;
	}
	sprite($head - 4, int(1 + sin($head / 4)) + 4, 0, '..u.', '.WW.', 'WkWW', 'WWWW', '.WW.');
}

# Finn leads with a two-frame walk and a bounce, pace set by CPU ($walk accumulates
# so speed changes never teleport him); Jake trails, blinks, and every 8 s stretches
# as tall as memory pressure allows; BMO stands to the right
my $walk = 0;

sub party {
	my $s      = shift;
	my $ground = $h - 2;
	my $span   = $w - 40;    # party is 24 px wide and must stay left of BMO
	$span = 1 if $span < 1;
	my $pos  = int($walk) % (2 * $span);
	my $flip = $pos >= $span;
	$pos = 2 * $span - $pos if $flip;
	my $left = 2 + $pos;
	my $step = int($walk) % 2;

	my ($fx, $jx) = $flip ? ($left, $left + 12) : ($left + 14, $left);
	sprite($fx, $ground - $step, $flip, @finn_body, @{ $finn_legs[$step] });

	my $ph  = $s - 8 * int($s / 8);
	my $amp = 1 + int($mem / 20);
	$amp = 5 if $amp > 5;
	my $stretch = $ph < 4 ? int($amp * sin($ph / 4 * 3.14159)) : 0;
	my @legs    = @{ $jake_legs[$step] };
	my @body    = (@jake_head, ($legs[0]) x ($stretch + 1), $legs[1]);
	@body[2 .. 3] = @jake_blink if int($s * 8) % 24 < 2;
	sprite($jx, $ground - ($stretch ? 0 : $step), $flip, @body);

	sprite($w - 12, $ground, 0, @bmo);
}

sub render {
	my ($out, $fg, $bg) = ("\e[H", '', '');
	for (my $y = 0; $y < $h; $y += 2) {
		for my $x (0 .. $w - 1) {
			my ($t, $b) = ($px[$y][$x], $px[$y + 1][$x]);
			my ($glyph, $f, $k) =
			    $t eq '' && $b eq '' ? (' ', '', '')
			  : $t eq ''             ? ('▄', $b, '')
			  :                        ('▀', $t, $b);
			if ($f ne $fg) { $out .= $f eq '' ? "\e[39m" : sprintf("\e[38;2;%d;%d;%dm", map { hex } unpack '(A2)3', $f); $fg = $f }
			if ($k ne $bg) { $out .= $k eq '' ? "\e[49m" : sprintf("\e[48;2;%d;%d;%dm", map { hex } unpack '(A2)3', $k); $bg = $k }
			$out .= $glyph;
		}
		($fg, $bg) = ('', '');
		$out .= "\e[0m\e[K" . ($y + 2 < $h ? "\n" : '');
	}
	print $out;
}

sub rgb { sprintf '%d;%d;%d', map { hex } unpack '(A2)3', $_[0] }

# text drawn over the pixels after each frame: the window number on BMO's mouth and
# a speech bubble when the theme is reacting to an event; render() repaints both away
sub overlays {
	return if $h < 16 || $w < 24;
	printf "\e[%d;%dH\e[38;2;%s;48;2;%sm%s", ($h - 8) / 2 + 1, $w - 8, rgb('1d1d1d'), rgb('c9f5df'), $win if $win ne '';
	if ($say ne '') {
		my $msg = " $say ";
		my $col = $w - 11 - length $msg;
		$col = 1 if $col < 1;
		printf "\e[2;%dH\e[38;2;%s;48;2;%sm%s", $col, rgb('1b1530'), rgb('fff5d6'), $msg;
	}
	print "\e[0m";
}

$| = 1;
print "\e[?25l\e[2J";
my $t0   = time;
my $prev = 0;
for (my $f = 0; ; $f++) {
	if ($f % 16 == 0) {
		my ($rows, $cols) = split ' ', `stty size < /dev/tty`;
		($w, $h) = (($cols || 80), 2 * ($rows || 9));
	}
	machine() if $f % 8 == 0;
	my $s    = time - $t0;
	my $hour = (localtime)[2];
	$walk += ($s - $prev) * (3 + $cpu / 12);    # CPU sets the pace (3..11 px/s)
	$prev = $s;
	clear_px();
	scenery($s, $hour);
	rainicorn($s, $hour);
	party($s);
	render();
	overlays();
	sleep 0.125;
}
