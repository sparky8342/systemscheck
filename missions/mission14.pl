#!/usr/bin/perl
use strict;
use warnings;

my @squares = (0, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 0);

my @grid;
my $fh;
open $fh, "<", "../inputs/14.txt";
while (my $line = <$fh>) {
	chomp($line);
	push @grid, [split/ /, $line];
}
close $fh;

my ($height, $width) = (scalar @grid, scalar @{$grid[0]});

my $coastline = 0;

for (my $y = 0; $y < $height - 1; $y++) {
	for (my $x = 0; $x < $width - 1; $x++) {
		my $square = (($grid[$y][$x] >= 0 ? 1 : 0) << 3) | 
			(($grid[$y][$x+1] >= 0 ? 1 : 0) << 2) | 
			(($grid[$y+1][$x] >= 0 ? 1 : 0) << 1) | 
			($grid[$y+1][$x+1] >= 0 ? 1 : 0);
		$coastline += $squares[$square];
	}
}

print "$coastline\n";
