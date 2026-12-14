# The mark before each invariant's name: held, broken, promised or
# unknown, as the last run of the tests that name it showed.
unit module IZ4::CLI::Marks;

use IZ4;
use IZ4::Document;
use IZ4::Help;
use IZ4::CLI::Repository;

#| The map behind the marks: the foundation is held word for word; each of
#| the project's own is held or broken by the last run of a test that names
#| it, unknown when that run could not assess it, and otherwise a promise
#| nothing yet shows.  Names are mapped short and long, as the file writes
#| them.  Returns the map; the checks come from the caller or the record.
sub mark-states(IZ4::Document $doc, IO::Path $root, :@checks = recorded-checks($root) --> Hash) is export {
    my %state = |foundation-ids().map(* => 'held');
    my %by-id;
    for @checks -> %c { %by-id{$_}.push(%c<outcome>) for |(%c<invariants> // ()) }
    my $tail = '.' ~ ($doc.domain // '');
    for $doc.invariants.grep(*.id.defined) -> $inv {
        my @o = |(%by-id{$inv.id} // ());
        my $s = !@o ?? 'promised' !! @o.grep(* eq 'failed') ?? 'broken' !! @o.all eq 'passed' ?? 'held' !! 'unknown';
        %state{$inv.id} = $s;
        %state{$inv.id.substr(0, * - $tail.chars)} = $s if $doc.domain && $inv.id.ends-with($tail);
    }
    %state;
}

#| Tell the renderer which invariants are held, so the diamond before each
#| name is closed (a test names it, or it is the foundation) or open.

sub mark-held(IO::Path $path) is export {
    my $doc = check-doc($path);
    return unless $doc.ok;
    mark-solid(mark-states($doc, $path.parent));
}
