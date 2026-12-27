#!/usr/bin/perl
use strict;
use warnings;

use Switch;
use Storable qw(dclone);

use constant {
	READY   => 0,
	ACTIVE  => 1,
	FADING  => 2,
	DORMANT => 3,
};

sub active_neighbours {
	my ($torus, $x, $y) = @_;
	my $active = 0;
	for my $x_dist (-2..2) {
		for my $y_dist (-2..2) {
			if ($x_dist == 0 && $y_dist == 0) {
				next;
			}
			my ($nx, $ny) = (($x + $x_dist) % 360, ($y + $y_dist) % 360);
			if ($torus->[$ny][$nx] == ACTIVE) {
				$active++;
			}
		}
	}
	return $active;
}

sub next_torus {
	my ($torus) = @_;
	my $next = dclone($torus);
	my $lit = 0;
	for my $x (0..359) {
		for my $y (0..359) {
			switch($torus->[$y][$x]) {
				case READY {
					if (active_neighbours($torus, $x, $y) >= 3) {
						$next->[$y][$x] = ACTIVE;
						$lit++;
					}
				}
				case ACTIVE { $next->[$y][$x] = FADING; $lit++ }
				case FADING { $next->[$y][$x] = DORMANT }
				case DORMANT { $next->[$y][$x] = READY }
			}
		}
	}
	return ($lit, $next);
}

my $fh;
open $fh, "<", "../inputs/15.txt";
chomp(my $data = <$fh>);
close $fh;

my $torus;
for (0..359) {
	my @row;
	for (0..359) {
		push @row, 0;
	}
	push @$torus, \@row;
}

foreach my $region (split/;/, $data) {
	$region =~ /^\((\d+), (\d+)\)->(\w+)/;
	my ($x, $y, $type_name) = ($1, $2, $3);
	my $type;
	switch($type_name) {
		case 'active'  { $type = ACTIVE }
		case 'fading'  { $type = FADING }
		case 'dormant' { $type = DORMANT }
	}
	$torus->[$y][$x] = $type;
}

my $lit;
for (1..10) {
	($lit, $torus) = next_torus($torus);
}
my $part1 = $lit;

my $iter = 11;
my $goal = 1_000_000;
my %cache;
while (1) {
	($lit, $torus) = next_torus($torus);
	if (exists($cache{$lit})) {
		my $period = $cache{$lit} - $iter;
		my $left = $goal - $iter;
		$iter += int($left / $period) * $period;
		last;
	}
	$cache{$lit} = $iter;
	$iter++;
}

for ($iter..$goal-1) {
	($lit, $torus) = next_torus($torus);
}
my $part2 = $lit;

printf("%d %d\n", $part1, $part2);
