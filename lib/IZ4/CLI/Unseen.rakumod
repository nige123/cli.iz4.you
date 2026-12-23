# Copyright Nige Ltd. Author: Nigel Hamilton.
# The record of exploring changes no person has seen yet.
#
# Exploring changes need no approval, but a change nobody has seen is how a
# promise drifts.  This small record, beside the checks record and outside
# every tree, holds each one from the words a person last saw to the words
# now, until they have seen it.  Seen is awareness, never authority: nothing
# here lets a change through that the gate would hold.
unit module IZ4::CLI::Unseen;

use IZ4::Register;
use IZ4::CLI::Talk;
use IZ4::CLI::Repository;

sub unseen-file(IO::Path $root --> IO::Path) { (checks-record($root) // return IO::Path).parent.add('unseen.json') }

#| The record: the changes not yet seen (items), and for each promise the
#| words a person last saw (seen).  Empty when there is none.
sub unseen-of(IO::Path $root --> Hash) is export {
    my $file  = unseen-file($root);
    my $read  = $file.defined && $file.f ?? (try Rakudo::Internals::JSON.from-json($file.slurp)) !! Nil;
    my %kept  = $read ~~ Associative ?? %$read !! %();
    %( items => %( |(%kept<items> // {}) ), seen => %( |(%kept<seen> // {}) ) );
}

#| Write the record.  One that cannot be written never fails a command.
sub keep-unseen(IO::Path $root, %record) is export {
    my $file = unseen-file($root) // return;
    try {
        $file.parent.mkdir;
        $file.spurt(json-encode(%( schema => 'iz4-unseen/1', items => %record<items>, seen => %record<seen> )) ~ "\n");
    }
}

#| Take what a gate found that it let through.  A change held for a person
#| is shown to them there, so only a pass or a warning is noted here.
sub note-unseen(IO::Path $root, %gate) is export {
    return unless (%gate<outcome> // '') ~~ /^ [pass|warn] /;
    my @changes = @(%gate<changes> // []).grep({ .<id>.defined && .<kind> eq any(<revised added removed>) });
    return unless @changes;

    my %record = unseen-of($root);
    note-one(%record, $_) for @changes;
    keep-unseen($root, %record);
}

#| One change, into the record.  The earliest words are kept when the
#| wording moves again; going back to them clears the entry; and words
#| already seen are not raised twice.
sub note-one(%record, %change) {
    my $id    = %change<id>;
    my $after = %change<after_digest> // %change<digest> // 'gone';
    my $seen  = %record<seen>{$id} // '';
    my $was   = %record<items>{$id};
    return if $seen eq $after and not $was.defined;

    if $was.defined and ($was<before_digest> // '') eq $after { %record<items>{$id}:delete; return }
    %record<items>{$id} = $was.defined ?? moved-again(%$was, %change, $after) !! first-noted(%change, $after);

    # a walk over old commits can pass through words a person has since seen
    %record<items>{$id}:delete if %record<items>{$id}<after_digest> eq $seen;
}

sub first-noted(%change, Str $after --> Hash) {
    %( kind          => %change<kind>,
       before        => (%change<before> // ''),
       after         => (%change<after> // ''),
       before_digest => (%change<before_digest> // ''),
       after_digest  => $after,
       at            => DateTime.now.utc.truncated-to('second').Str );
}

sub moved-again(%was, %change, Str $after --> Hash) {
    %( |%was,
       after        => (%change<after> // ''),
       after_digest => $after,
       kind         => (%was<kind> eq 'added' ?? 'added' !! %change<kind>) );
}

#| One unseen change, in the words themselves: they are the evidence.
sub unseen-lines(Str $id, %item --> List) is export {
    my $short = $id.split('.').head;
    my @lines = "  $short ({%item<kind> eq 'revised' ?? 'reworded' !! %item<kind>})";
    @lines.append: para("was:  {%item<before>}") if %item<before> ne '';
    @lines.append: para("now:  {%item<after>}")  if %item<after> ne '';
    @lines.List;
}
