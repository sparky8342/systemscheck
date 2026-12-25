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

sub next_torus {
	my ($torus) = @_;

	my %next = ();

	for my $x (0..359) {
		for my $y (0..359) {
			if (exists($torus->{$x}) && exists($torus->{$x}{$y})) {
				switch($torus->{$x}{$y}) {
					case ACTIVE { $next{$x}{$y} = FADING }
					case FADING { $next{$x}{$y} = DORMANT }
					case DORMANT {}
				}
			} else {
				my $active_neighbours = 0;
				for my $x_dist (-2..2) {
					for my $y_dist (-2..2) {
						if ($x_dist == 0 && $y_dist == 0) {
							next;
						}
						my ($nx, $ny) = (($x + $x_dist) % 360, ($y + $y_dist) % 360);
						if (exists($torus->{$nx}) && exists($torus->{$nx}{$ny}) && $torus->{$nx}{$ny} == ACTIVE) {
							$active_neighbours++;
						}
					}
				}
				if ($active_neighbours >= 3) {
					$next{$x}{$y} = ACTIVE;
				}
			}
		}
	}

	return \%next;
}

sub lit {
	my ($torus) = @_;

	my $amount = 0;

	for my $x (0..359) {
		for my $y (0..359) {
			if (exists($torus->{$x}) && exists($torus->{$x}{$y})) {
				switch($torus->{$x}{$y}) {
					case ACTIVE { $amount++ }
					case FADING { $amount++ }
				}
			}
		}
	}

	return $amount;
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

for (1..10) {
	$torus = next_torus($torus);
}

printf("%d\n", lit($torus));
