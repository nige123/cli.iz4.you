# iz4 seen: a person looks at the exploring changes nobody has seen yet.
unit module IZ4::Command::Seen;

use IZ4::Register;
use IZ4::CLI::Talk;
use IZ4::CLI::Repository;
use IZ4::CLI::Unseen;

sub seen-command(Bool :$json = False, Str :$file) is export {
    my $root = gate-root($file);
    my %d = unseen-of($root);
    my @ids = %d<items>.keys.sort;
    if $json {
        say json-encode(%( schema => 'iz4-unseen/1', items => %d<items>, note => 'seen records awareness, never approval' ));
        return 0;
    }
    unless @ids {
        calm('iz4 seen', 'Every exploring change has been seen.');
        return 0;
    }
    head('seen', 'exploring changes not yet seen');
    unless interactive() {
        for @ids -> $id { .say for unseen-lines($id, %d<items>{$id}); say '' }
        say next-line('iz4 seen', 'at a terminal: marking these takes a person; nothing was marked');
        return 0;
    }
    my ($marked, $done) = 0, 0;
    for @ids -> $id {
        .say for unseen-lines($id, %d<items>{$id});
        my $answer = (ask('  Seen? [y/n/q] ') // 'q').trim.lc;
        say '';
        last if $answer.starts-with('q');
        $done++;
        next unless $answer.starts-with('y');
        %d<seen>{$id} = %d<items>{$id}<after_digest>;
        %d<items>{$id}:delete;
        $marked++;
    }
    keep-unseen($root, %d);
    say "Seen $marked, left {+@ids - $marked}. Seeing a change records that you know, not that it is agreed.";
    say next-line("iz4 establish NAME", 'when a promise is agreed') if $marked;
    0;
}
