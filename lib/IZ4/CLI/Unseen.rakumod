# The record of exploring changes no person has seen yet.
unit module IZ4::CLI::Unseen;

use IZ4::Register;
use IZ4::CLI::Talk;
use IZ4::CLI::Repository;

#| Exploring changes need no approval, but a change nobody has seen is how a
#| promise drifts.  This small record, beside the checks record and outside
#| every tree, holds each one from the words a person last saw to the words
#| now, until they have seen it.  Seen is awareness, never authority: nothing
#| here lets a change through that the gate would hold.
sub unseen-file(IO::Path $root --> IO::Path) { (checks-record($root) // return IO::Path).parent.add('unseen.json') }
sub unseen-of(IO::Path $root --> Hash) is export {
    my $f = unseen-file($root);
    my $d = $f.defined && $f.f ?? (try Rakudo::Internals::JSON.from-json($f.slurp)) !! Nil;
    my %d = $d ~~ Associative ?? %$d !! %();
    %( items => %( |(%d<items> // {}) ), seen => %( |(%d<seen> // {}) ) );
}
sub keep-unseen(IO::Path $root, %d) is export {
    my $f = unseen-file($root) // return;
    try { $f.parent.mkdir; $f.spurt(json-encode(%( schema => 'iz4-unseen/1', items => %d<items>, seen => %d<seen> )) ~ "\n") }
}

#| Take what a gate found that it let through.  A change held for a person
#| is shown to them there, so only a pass or a warning is noted here.  The
#| earliest words are kept when the wording moves again; going back to them
#| clears the entry; and words already seen are not raised twice.
sub note-unseen(IO::Path $root, %g) is export {
    return unless (%g<outcome> // '') ~~ /^ [pass|warn] /;
    my @changes = @(%g<changes> // []).grep({ .<id>.defined && .<kind> eq any(<revised added removed>) });
    return unless @changes;
    my %d = unseen-of($root);
    for @changes -> %c {
        my $id = %c<id>;
        my $after = %c<after_digest> // %c<digest> // 'gone';
        next if (%d<seen>{$id} // '') eq $after && !(%d<items>{$id}:exists);
        with %d<items>{$id} -> %was {
            if (%was<before_digest> // '') eq $after { %d<items>{$id}:delete; next }
            %d<items>{$id} = %( |%was, after => (%c<after> // ''), after_digest => $after, kind => (%was<kind> eq 'added' ?? 'added' !! %c<kind>) );
        }
        else {
            %d<items>{$id} = %( kind => %c<kind>, before => (%c<before> // ''), after => (%c<after> // ''),
                                before_digest => (%c<before_digest> // ''), after_digest => $after,
                                at => DateTime.now.utc.truncated-to('second').Str );
        }
        # a walk over old commits can pass through words a person has since seen
        %d<items>{$id}:delete if (%d<items>{$id} // {})<after_digest> eq (%d<seen>{$id} // '');
    }
    keep-unseen($root, %d);
}

#| One unseen change, in the words themselves: they are the evidence.
sub unseen-lines(Str $id, %i --> List) is export {
    my $short = $id.split('.').head;
    my @l = "  $short ({%i<kind> eq 'revised' ?? 'reworded' !! %i<kind>})";
    @l.append: para("was:  {%i<before>}") if %i<before> ne '';
    @l.append: para("now:  {%i<after>}")  if %i<after> ne '';
    @l.List;
}
