use strict;
use warnings;

# Count occurrences of each word
sub count_words {
    my ($line) = @_;
    my %counts;
    $line =~ s/[^a-z ]//gi;
    for my $word (split / +/, lc $line) {
        $counts{$word}++;
    }
    return %counts;
}

my %words = count_words("One, two, one!");
print "$words{one}\n";
