#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: join-scores.sh NAMES SCORES" >&2
  exit 2
fi
for f in "$1" "$2"; do
  if [ ! -f "$f" ]; then
    printf 'join-scores.sh: not a file: %s\n' "$f" >&2
    exit 1
  fi
done
perl -e '
my ($names_file, $scores_file) = @ARGV;
my (%name, %total);
open my $nf, "<", $names_file or die "cannot open $names_file: $!\n";
while (my $line = <$nf>) {
  chomp $line;
  my ($id, $name) = split /\s+/, $line;
  next unless defined $name;
  $name{$id} = $name;
  $total{$id} = 0;
}
close $nf;
open my $sf, "<", $scores_file or die "cannot open $scores_file: $!\n";
while (my $line = <$sf>) {
  chomp $line;
  my ($id, $score) = split /\s+/, $line;
  $total{$id} += $score if defined $score && exists $total{$id};
}
close $sf;
for my $id (sort { $a <=> $b } keys %name) {
  print "$name{$id} $total{$id}\n";
}
' "$1" "$2"
