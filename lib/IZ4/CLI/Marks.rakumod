# Copyright Nige Ltd. Author: Nigel Hamilton.
# The mark before each invariant's name: held, broken, promised or
# unknown, as the last run of the tests that name it showed.
unit module IZ4::CLI::Marks;

use IZ4;
use IZ4::Intent::Document;
use IZ4::CLI::Help;
use IZ4::CLI::Naming;
use IZ4::CLI::Repository;

#| The map behind the marks: the foundation is held word for word; each of
#| the project's own is held or broken by the last run of a test that names
#| it, unknown when that run could not assess it, and otherwise a promise
#| nothing yet shows.  Names are mapped short and long, as the file writes
#| them.  Returns the map; the checks come from the caller or the record.
sub mark-states(IZ4::Intent::Document $doc, IO::Path $root, :@checks = recorded-checks($root) --> Hash) is export {
    my %outcomes;      # an invariant's name -> the outcome of each test that names it
    for @checks -> %check { %outcomes{$_}.push(%check<outcome>) for |(%check<invariants> // ()) }

    my %state = |foundation-ids().map(* => 'held');
    for $doc.invariants.grep(*.id.defined) -> $inv {
        my $mark = mark-from(|(%outcomes{$inv.id} // ()));
        %state{$inv.id} = $mark;
        %state{short-name($inv.id, $doc.domain)} = $mark;
    }
    %state;
}

#| One invariant's mark, from the outcomes of the tests that name it.
sub mark-from(*@outcomes --> Str) {
    return 'promised' unless @outcomes;
    return 'broken'   if @outcomes.grep(* eq 'failed');
    @outcomes.all eq 'passed' ?? 'held' !! 'unknown';
}

#| Tell the renderer which invariants are held, so the diamond before each
#| name is closed (a test names it, or it is the foundation) or open.
sub mark-held(IO::Path $path) is export {
    my $doc = check-doc($path);
    return unless $doc.ok;
    mark-solid(mark-states($doc, $path.parent));
}
