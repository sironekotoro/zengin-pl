use strict;
use warnings;
use utf8;
use Test::More;
use Zengin::Pl;

{
    package Local::Banks;
    our @ISA = ('Zengin::Pl');
    sub get_all_banks { return $_[0]->{banks} }
}

# Each pair represents equivalent literal search text and stored text.
my @pairs = ( [ 'ｶﾞ', 'が' ], [ 'パ', 'ぱ' ], [ 'Ａ', 'a' ], [ '１', '1' ],
    map { [ $_, $_ ] } split //, '銀行🏦.*+?[](){}^$|#' . "\\\0" );
my $client = Local::Banks->new;
srand 2026;
for my $case (1 .. 256) {
    my ($query, $name) = ('', '');
    for (1 .. 1 + int rand 32) {
        my $pair = $pairs[int rand @pairs];
        $query .= $pair->[0];
        $name  .= $pair->[1];
    }
    $client->{banks} = {
        '0001' => { code => '0001', name => "東${name}西" },
        '0002' => { code => '0002', name => '南北' },
    };
    is_deeply([map { $_->{code} } @{$client->search($query)}], ['0001'],
        "literal normalized search case $case") or diag explain $query;
}
done_testing;
