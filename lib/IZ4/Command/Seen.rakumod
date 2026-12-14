# iz4 seen: a person looks at the exploring changes nobody has seen yet.
# Seeing a change records that they know of it, never that it is agreed.
unit module IZ4::Command::Seen;

use IZ4::Register;
use IZ4::CLI::Talk;
use IZ4::CLI::Repository;
use IZ4::CLI::Unseen;

sub seen-command(Bool :$json = False, Str :$file) is export {
    my $root   = gate-root($file);
    my %unseen = unseen-of($root);
    my @ids    = %unseen<items>.keys.sort;
    return print-the-document(%unseen) if $json;
    return say-all-are-seen()          unless @ids;

    head('seen', 'exploring changes not yet seen');
    return list-them(%unseen, @ids) unless interactive();

    my $marked = mark-what-the-person-has-seen(%unseen, @ids);
    keep-unseen($root, %unseen);
    say "Seen $marked, left {+@ids - $marked}. Seeing a change records that you know, not that it is agreed.";
    say next-line("iz4 establish NAME", 'when a promise is agreed') if $marked;
    0;
}

sub print-the-document(%unseen --> Int) {
    say json-encode(%( schema => 'iz4-unseen/1', items => %unseen<items>, note => 'seen records awareness, never approval' ));
    0;
}

sub say-all-are-seen(--> Int) {
    calm('iz4 seen', 'Every exploring change has been seen.');
    0;
}

#| Nobody is at a terminal to say what they have seen: list, and mark nothing.
sub list-them(%unseen, @ids --> Int) {
    for @ids -> $id {
        .say for unseen-lines($id, %unseen<items>{$id});
        say '';
    }
    say next-line('iz4 seen', 'at a terminal: marking these takes a person; nothing was marked');
    0;
}

#| Each change is shown and the person asked; only a yes marks it.  Returns
#| how many were marked.
sub mark-what-the-person-has-seen(%unseen, @ids --> Int) {
    my $marked = 0;
    for @ids -> $id {
        .say for unseen-lines($id, %unseen<items>{$id});
        my $answer = (ask('  Seen? [y/n/q] ') // 'q').trim.lc;
        say '';
        last if $answer.starts-with('q');
        next unless $answer.starts-with('y');
        %unseen<seen>{$id} = %unseen<items>{$id}<after_digest>;
        %unseen<items>{$id}:delete;
        $marked++;
    }
    $marked;
}
