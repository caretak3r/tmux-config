#!/usr/bin/perl
# Floating CRT scope (phosphor's @widget_cmd, <prefix> A): plots the live CPU
# and net-level series hud.sh keeps in $TMPDIR/tmux-hud.state as decaying amber
# traces on dark glass, with a graticule, a trigger line at the @alarm CPU
# threshold (85), an 8 fps sweep beam and RX/TX VU bars. Half-block pixels like
# ooo.pl; sized for a 9-row widget pane (8 pixel rows + 1 readout row).
use strict;
use warnings;
use utf8;
use Time::HiRes qw(time sleep);
binmode STDOUT, ':encoding(UTF-8)';

my $state = ($ENV{TMPDIR} || '/tmp') . '/tmux-hud.state';
my ($w, $h) = (80, 16);    # pixel grid; the footer row is text, not pixels
my @px;

sub dot { my ($x, $y, $c) = @_; $px[$y][$x] = $c if $x >= 0 && $x < $w && $y >= 0 && $y < $h }

# hud.sh trace() decay ladder: newest samples glow, older ones fade into the glass
sub age_hot { my $a = shift; $a < 2 ? 'ffb000' : $a < 6 ? 'c98a00' : $a < 11 ? '6b4a00' : '3d2a00' }
sub age_dim { my $a = shift; $a < 2 ? 'b87800' : $a < 6 ? '7a5200' : $a < 11 ? '4e3600' : '2a1c00' }

sub human {
	my $b = shift;
	my @u = ('B', 'K', 'M', 'G');
	my $i = 0;
	while ($b >= 1024 && $i < 3) { $b /= 1024; $i++ }
	return sprintf($b < 10 && $i ? '%.1f%s' : '%d%s', $b, $u[$i]);
}

# piecewise-linear trace through the samples, coloured by sample age, with
# vertical joins between columns so steps read as one beam line
sub trace {
	my ($vals, $max, $shade) = @_;
	my $last = $#$vals;
	return if $last < 0;
	my $py;
	for my $x (0 .. $w - 1) {
		my $pos = $last ? $x * $last / ($w - 1) : 0;
		my $i   = int $pos;
		my $f   = $pos - $i;
		my $v   = $i < $last ? $vals->[$i] * (1 - $f) + $vals->[$i + 1] * $f : $vals->[$last];
		my $y   = int(($h - 1) * (1 - $v / $max) + 0.5);
		my $c   = $shade->($last - ($f > 0.5 ? $i + 1 : $i));
		if (defined $py && abs($y - $py) > 1) { dot($x, $_, $c) for ($y < $py ? $y .. $py : $py .. $y) }
		else { dot($x, $y, $c) }
		$py = $y;
	}
}

sub render {
	my ($out, $fg, $bg) = ("\e[H", '', '');
	for (my $y = 0; $y < $h; $y += 2) {
		for my $x (0 .. $w - 1) {
			my ($t, $b) = ($px[$y][$x], $px[$y + 1][$x]);
			if ($t ne $fg) { $out .= sprintf("\e[38;2;%d;%d;%dm", map { hex } unpack '(A2)3', $t); $fg = $t }
			if ($b ne $bg) { $out .= sprintf("\e[48;2;%d;%d;%dm", map { hex } unpack '(A2)3', $b); $bg = $b }
			$out .= '▀';
		}
		($fg, $bg) = ('', '');
		$out .= "\e[0m\e[K\n";
	}
	print $out;
}

sub vu {
	my ($lbl, $r) = @_;
	my $n = $r >= 100 ? int((log($r) / log(10) - 2) * 10 / 6 + 1) : 0;    # 100 B/s .. 100 MB/s, like hud.sh
	$n = 10 if $n > 10;
	return sprintf "\e[38;2;107;74;0m%s \e[38;2;255;176;0m%s\e[38;2;61;42;0m%s\e[38;2;201;138;0m %-5s",
		$lbl, '▮' x $n, '▯' x (10 - $n), human($r);
}

sub footer {
	my ($drx, $dtx, $live, $hot) = @_;
	my ($lbl, $val) = ("\e[38;2;107;74;0m", "\e[38;2;201;138;0m");
	my $left = $live
		? "${lbl}CH1 ${val}CPU ${lbl}CH2 ${val}NET ${lbl}TB ${val}1s/div " . ($hot ? "\e[38;2;255;95;0m\e[1mTRIG 85\e[22m" : "${lbl}TRIG ${val}85")
		: "\e[38;2;255;95;0m\e[1mNO SIGNAL\e[22m";
	print "\e[0m\e[48;2;12;8;0m\e[K $left" . ($w >= 78 ? '  ' . vu('RX', $drx) . ' ' . vu('TX', $dtx) : '') . "\e[0m";
}

$| = 1;
print "\e[?25l\e[2J";
my $t0 = time;
for (my $f = 0; ; $f++) {
	if ($f % 16 == 0) {
		my ($r, $c) = split ' ', `stty size < /dev/tty 2>/dev/null`;
		$w = $c || 80;
		$h = 2 * (($r || 9) - 1);
		$h = 2 if $h < 2;
	}
	my $s = time - $t0;
	my (@cpu, @net);
	my ($drx, $dtx) = (0, 0);
	if (open my $fh, '<', $state) {
		while (<$fh>) {
			if    (/^hist +(.+)/)          { @cpu = split ' ', $1 }
			elsif (/^neth +(.+)/)          { @net = split ' ', $1 }
			elsif (/^rate +(\S+) +(\S+)/)  { ($drx, $dtx) = ($1, $2) }
		}
		close $fh;
	}
	@px = map { [('0c0800') x $w] } 1 .. $h;

	for (my $y = 3; $y < $h; $y += 4) {                        # graticule dots
		for (my $x = 2; $x < $w; $x += 10) { dot($x, $y, '241800') }
	}
	my $hot = @cpu && $cpu[-1] >= 85;
	my $ty = int(($h - 1) * 0.15 + 0.5);                       # trigger line at CPU 85
	for (my $x = 0; $x < $w; $x++) { dot($x, $ty, $hot ? 'ff5f00' : '3d2a00') if $x % 6 < 3 }
	trace(\@net, 4.5, \&age_dim);
	trace(\@cpu, 100, \&age_hot);
	my $sx = int(($s / 2 - int($s / 2)) * $w);                 # 2 s sweep beam
	for my $y (0 .. $h - 1) { $px[$y][$sx] = $px[$y][$sx] eq '0c0800' ? '1c1200' : 'ffe08a' }
	render();
	footer($drx, $dtx, scalar @cpu, $hot);
	sleep 0.125;
}
