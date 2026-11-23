#!/usr/bin/perl
use strict;
use warnings;
use List::Util qw(max);

my @dirs = ([0, 1], [0, -1], [1, 0], [-1, 0], [1, 1], [1, -1], [-1, 1], [-1, -1]);

my $fh;
open $fh, "<", "../inputs/13.txt";
chomp(my $data = <$fh>);

my %land;

foreach my $coord (split/:/, $data) {
	my ($x, $y) = split/,/, $coord;
	$land{$x . "_" . $y} = undef;
}

my $islands = 0;

while (scalar keys %land) {
	my $start;
	foreach my $key (keys %land) {
		$start = $key;
		last;
	}

	my ($x, $y) = split/_/, $start;

	my @queue = ([$x, $y]);
	my %visited;
	$visited{$x . '_' . $y} = undef;

	while (@queue) {
		my $pos = shift @queue;

		delete($land{$pos->[0] . '_' . $pos->[1]});

		for my $dir (@dirs) {
			my ($new_x, $new_y) = ($pos->[0] + $dir->[0], $pos->[1] + $dir->[1]);
			if (exists($land{$new_x . "_" . $new_y})) {
				if (!exists($visited{$new_x . '_' . $new_y})) {
					push @queue, [$new_x, $new_y];
					$visited{$new_x . '_' . $new_y} = undef;
				}
			}
		}
	}

	$islands++;
}

print "$islands\n";
