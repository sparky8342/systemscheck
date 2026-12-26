#!/usr/bin/perl
use strict;
use warnings;

use Switch;

use constant {
	READY => 0,
	ACTIVE => 1,
	FADING => 2,
	DORMANT => 3,
};

sub region_type {
	my ($torus, $x, $y) = @_;
	if (exists($torus->{$x}) && exists($torus->{$x}{$y})) {
		return $torus->{$x}{$y};
	} else {
		return READY;
	}
}

sub active_neighbours {
	my ($torus, $x, $y) = @_;
	my $active = 0;
	for my $x_dist (-2..2) {
		for my $y_dist (-2..2) {
			if ($x_dist == 0 && $y_dist == 0) {
				next;
			}
			my ($nx, $ny) = (($x + $x_dist) % 360, ($y + $y_dist) % 360);
			if (region_type($torus, $nx, $ny) == ACTIVE) {
				$active++;
			}
		}
	}
	return $active;
}

sub next_torus {
	my ($torus) = @_;
	my %next = ();
	my $lit = 0;
	for my $x (0..359) {
		for my $y (0..359) {
			switch(region_type($torus, $x, $y)) {
				case READY {
					if (active_neighbours($torus, $x, $y) >= 3) {
						$next{$x}{$y} = ACTIVE;
						$lit++;
					}
				}
				case ACTIVE { $next{$x}{$y} = FADING; $lit++ }
				case FADING { $next{$x}{$y} = DORMANT }
				case DORMANT {}
			}
		}
	}
	return ($lit, \%next);
}

my $fh;
open $fh, "<", "../inputs/15.txt";
chomp(my $data = <$fh>);
close $fh;

my $torus = {};
foreach my $region (split/;/, $data) {
	$region =~ /^\((\d+), (\d+)\)->(\w+)/;
	my ($x, $y, $type_name) = ($1, $2, $3);
	my $type;
	switch($type_name) {
		case 'active'  { $type = ACTIVE }
		case 'fading'  { $type = FADING }
		case 'dormant' { $type = DORMANT }
	}
	$torus->{$x}{$y} = $type;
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
