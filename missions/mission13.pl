#!/usr/bin/perl
use strict;
use warnings;
use List::Util qw(max);

my @edges = ([0, 1], [0, -1], [1, 0], [-1, 0]);
my @dirs = ([0, 1], [0, -1], [1, 0], [-1, 0], [1, 1], [1, -1], [-1, 1], [-1, -1]);

sub hash_key {
	my ($x, $y) = @_;
	return sprintf("%d_%d", $x, $y);
}

sub unpack_key {
	my ($key) = @_;
	return split/_/, $key;
}

my $fh;
open $fh, "<", "../inputs/13.txt";
chomp(my $data = <$fh>);

my %land;

foreach my $coord (split/:/, $data) {
	my ($x, $y) = split/,/, $coord;
	$land{hash_key($x, $y)} = undef;
}

my $islands = 0;
my $coastline = 0;

while (scalar keys %land) {
	my $start;
	foreach my $key (keys %land) {
		$start = $key;
		last;
	}

	my @queue = ($start);
	my %visited;
	$visited{$start} = undef;

	while (@queue) {
		my $pos = shift @queue;
		my ($x, $y) = unpack_key($pos);

		for my $dir (@edges) {
			my ($new_x, $new_y) = ($x + $dir->[0], $y + $dir->[1]);
			my $new_pos = hash_key($new_x, $new_y);
			if (!exists($land{$new_pos})) {
				$coastline++;
			}
		}

		for my $dir (@dirs) {
			my ($new_x, $new_y) = ($x + $dir->[0], $y + $dir->[1]);
			my $new_pos = hash_key($new_x, $new_y);
			if (exists($land{$new_pos})) {
				if (!exists($visited{$new_pos})) {
					push @queue, $new_pos;
					$visited{$new_pos} = undef;
				}
			}
		}
	}

	for my $pos (keys %visited) {
		delete($land{$pos});
	}

	$islands++;
}

printf("%d\n%d\n", $islands, $coastline);
