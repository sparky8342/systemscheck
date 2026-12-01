#!/usr/bin/perl
use strict;
use warnings;

use List::Util qw(max);
use Storable qw(dclone);

my @squares = (0, 1, 1, 1, 1, 2, 1, 1, 1, 1, 2, 1, 1, 1, 1, 0);

# top, right, down, left
my @connections = (
	[],
	[0, 0, 1, 1],
	[0, 1, 1, 0],
	[0, 1, 0, 1],
	[1, 1, 0, 0],
	[1, 1, 1, 1],
	[1, 0, 1, 0],
	[1, 0, 0, 1],
	[1, 0, 0, 1],
	[1, 0, 1, 0],
	[1, 1, 1, 1],
	[1, 1, 0, 0],
	[0, 1, 0, 1],
	[0, 1, 1, 0],
	[0, 0, 1, 1],
	[],
);


my ($width, $height);

sub marching_squares {
	my ($grid, $elevation) = @_;

	my @contour_grid;
	for (my $y = 0; $y < $height - 1; $y++) {
		my @row;
		for (my $x = 0; $x < $width - 1; $x++) {
			my $square = (($grid->[$y][$x] > $elevation ? 1 : 0) << 3) |
				(($grid->[$y][$x+1] > $elevation ? 1 : 0) << 2) |
				(($grid->[$y+1][$x+1] > $elevation ? 1 : 0) << 1) |
				($grid->[$y+1][$x] > $elevation ? 1 : 0);
			push @row, $square;
		}
		push @contour_grid, \@row;
	}

	return \@contour_grid;
}

sub find_contours {
	my ($grid) = @_;
	$grid = dclone($grid);

	my %contours;
	my %seen;

	my ($w, $h) = (scalar @{$grid->[0]}, scalar @$grid);

	for (my $y = 0; $y < $h; $y++) {
		for (my $x = 0; $x < $w; $x++) {
			if (exists($seen{$x . '_' . $y})) {
				next;
			}
			if ($grid->[$y][$x] != 0 && $grid->[$y][$x] != 15) {
				my ($valid, $contour_squares) = trace_contour($grid, $x, $y);
				if ($valid) {
					$contours{join(":", sort @$contour_squares)} = undef;
				}
				foreach my $pos (@$contour_squares) {
					$seen{$pos} = undef;
				}
			}
		}
	}

	return \%contours;
}

sub trace_contour {
	my ($grid, $x, $y) = @_;

	my $start = { x => $x, y => $y };
	my $last_move = "";

	my @squares = ( $x . '_' . $y );

	while (1) {
		if ($grid->[$y][$x] == 5) {
			if ($last_move eq "R" && $connections[$grid->[$y][$x]][0] == 1 && $connections[$grid->[$y-1][$x]][2] == 1) { # up
				$y--;
				$last_move = "U";
			} elsif ($last_move eq "U" && $connections[$grid->[$y][$x]][1] == 1 && $connections[$grid->[$y][$x+1]][3] == 1) { # right
				$x++;
				$last_move = "R";
			} elsif ($last_move eq "L" && $connections[$grid->[$y][$x]][2] == 1 && $connections[$grid->[$y+1][$x]][0] == 1) { # down
				$y++;
				$last_move = "D";
			} elsif ($last_move eq "D" && $connections[$grid->[$y][$x]][3] == 1 && $connections[$grid->[$y][$x-1]][1] == 1) { # left
				$x--;
				$last_move = "L";
			} else {
				return (0, \@squares);
			}
		} elsif ($grid->[$y][$x] == 10) {
			if ($last_move eq "L" && $connections[$grid->[$y][$x]][0] == 1 && $connections[$grid->[$y-1][$x]][2] == 1) { # up
				$y--;
				$last_move = "U";
			} elsif ($last_move eq "D" && $connections[$grid->[$y][$x]][1] == 1 && $connections[$grid->[$y][$x+1]][3] == 1) { # right
				$x++;
				$last_move = "R";
			} elsif ($last_move eq "R" && $connections[$grid->[$y][$x]][2] == 1 && $connections[$grid->[$y+1][$x]][0] == 1) { # down
				$y++;
				$last_move = "D";
			} elsif ($last_move eq "U" && $connections[$grid->[$y][$x]][3] == 1 && $connections[$grid->[$y][$x-1]][1] == 1) { # left
				$x--;
				$last_move = "L";
			} else {
				return (0, \@squares);
			}
		} elsif ($last_move ne "D" && $connections[$grid->[$y][$x]][0] == 1 && $connections[$grid->[$y-1][$x]][2] == 1) { # up
			$y--;
			$last_move = "U";
		} elsif ($last_move ne "L" && $connections[$grid->[$y][$x]][1] == 1 && $connections[$grid->[$y][$x+1]][3] == 1) { # right
			$x++;
			$last_move = "R";
		} elsif ($last_move ne "U" && $connections[$grid->[$y][$x]][2] == 1 && $connections[$grid->[$y+1][$x]][0] == 1) { # down
			$y++;
			$last_move = "D";
		} elsif ($last_move ne "R" && $connections[$grid->[$y][$x]][3] == 1 && $connections[$grid->[$y][$x-1]][1] == 1) { # left
			$x--;
			$last_move = "L";
		} else {
			return (0, \@squares);
		}

		if ($x == $start->{x} && $y == $start->{y}) {
			return (1, \@squares);
		}

		push @squares, $x . '_' . $y;
	}
}

my $max_height = 0;

my @grid;
my $fh;
open $fh, "<", "../inputs/14.txt";
while (my $line = <$fh>) {
	chomp($line);
	my @elevations = split/ /, $line;
	push @grid, \@elevations;
	$max_height = max($max_height, $_) foreach @elevations;
}
close $fh;

($height, $width) = (scalar @grid, scalar @{$grid[0]});

my $coastline = 0;

for (my $y = 0; $y < $height - 1; $y++) {
	for (my $x = 0; $x < $width - 1; $x++) {
		my $square = (($grid[$y][$x] >= 0 ? 1 : 0) << 3) | 
			(($grid[$y][$x+1] >= 0 ? 1 : 0) << 2) | 
			(($grid[$y+1][$x+1] >= 0 ? 1 : 0) << 1) |
			($grid[$y+1][$x] >= 0 ? 1 : 0);
		$coastline += $squares[$square];
	}
}

my %contours;

for (my $elevation = -1; $elevation < $max_height; $elevation++) {
	my $contour_grid = marching_squares(\@grid, $elevation);
	my $c = find_contours($contour_grid, $elevation);
	foreach my $contour (keys %$c) {
		$contours{$contour} = undef;
	}
}

printf("%d\n%d\n", $coastline, scalar keys %contours);
