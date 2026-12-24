# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 status` says: which sentence is said, and what goes
# in it.  The sentences themselves are in lib/IZ4/Words/EN/Status.rakumod,
# each under a key that begins 'status.', so they can be read, rewritten
# and translated as writing.
unit module IZ4::Command::Status::Words;

use IZ4::CLI::Talk;
use IZ4::Words;

# ------------------------------------------------------------ when, and how settled

#| How long ago, in a person's words.
sub ago(Str $iso --> Str) is export {
    my $then = try DateTime.new($iso);
    return phrase('status.earlier') without $then;
    my $seconds = (DateTime.now - $then).Int;
    return phrase('status.seconds-ago', n => $seconds)              if $seconds < 60;
    return phrase('status.minutes-ago', n => ($seconds / 60).Int)   if $seconds < 3600;
    return phrase('status.hours-ago', n => ($seconds / 3600).Int)   if $seconds < 86400;
    phrase('status.days-ago', n => ($seconds / 86400).Int);
}

#| How settled a project's promises are, in a word or two.
sub how-settled(Int $own, Int $exploring --> Str) is export {
    return phrase('status.how-settled.no-promises-of-its') unless $own;
    return 'exploring'   if $exploring == $own;
    return 'established' unless $exploring;
    phrase('status.how-settled.of-established', own => $own - $exploring, own-b => $own);
}

# ------------------------------------------------------------ what shows each invariant

#| What one run of a test showed, as the row beside an invariant says it.
sub outcome-in-words(%check --> Str) is export {
    given %check<outcome> {
        when 'passed' { (%check<alongside> // '') eq 'failed' ?? phrase('status.outcome-in-words.passed-alone-failed-beside') !! 'passed' }
        when 'failed' { 'FAILED' }
        default       { phrase('status.outcome-in-words.not-run', outcome => $_) }
    }
}

#| What a change to this invariant requires, where that is worth a word.
sub how-it-is-governed($inv --> Str) is export {
    return $inv.exploring ?? phrase('status.how-it-is-governed') !! '' if $inv.card;
    $inv.protection ?? "; {$inv.protection}" !! '';      # a file in an earlier form
}

#| The tests that ran for an invariant, each with what it showed.
sub tests-in-words(@tests --> Str) is export {
    @tests.map({ "{.<file>} {outcome-in-words($_)}" }).join(', ');
}

#| What stands behind an invariant when none of its tests ran.
sub evidence-without-a-run(Str $state, Str $files, Bool :$checks-wanted --> Str) is export {
    given $state {
        when 'named' { ($checks-wanted ?? phrase('status.evidence-without-a-run.named-by') !! phrase('status.evidence-without-a-run.not-checked-named-by')) ~ $files }
        when 'none'  { phrase('status.evidence-without-a-run.no-test-yet') }
        default      { phrase('status.evidence-without-a-run.a-test-not-yet', kind => $_) }
    }
}

# ------------------------------------------------------------ the next steps that are sentences

#| A failing test is never a reason to send anyone to approve: the promise
#| stands as written until a person changes it.
sub make-it-pass(%check --> Str) is export {
    phrase('status.make-it-pass', check => %check<file>, check-b => %check<invariants>.join(', '));
}

sub run-them-one-at-a-time(Int $collided --> Str) is export {
    phrase('status.run-them-one-at-a-time', collided => counted($collided, 'test'));
}

# ------------------------------------------------------------ the screen

sub unseen-changes(Int $unseen --> Str) is export {
    phrase('status.unseen-changes', unseen => $unseen, unseen-b => s-for($unseen));
}

#| The heading row over the invariants: how many, and how many held.
sub invariants-summary(Int $own, Int $percent, Int $held, %count --> Str) is export {
    my $others = <promised broken unknown>.grep({ %count{$_} }).map({ ", {%count{$_}} $_" }).join;
    phrase('status.invariants-summary', own => $own, percent => $percent, held => $held) ~ $others;
}

#| When every one of them held, it is said plainly, last.
sub all-of-them-held(Int $own, Bool :$ran --> Str) is export {
    phrase('status.all-of-them-held.all-held-of-invariants', own => $own)
        ~ ($ran ?? phrase('status.all-of-them-held.just-now') !! phrase('status.all-of-them-held.at-the-last-run')) ~ phrase('status.all-of-them-held.and-the-foundation-word');
}

# ------------------------------------------------------------ the table of the work

sub staged-files(Int $staged --> Str) is export {
    $staged ?? "{counted($staged, 'file')} staged" !! phrase('status.staged-files');
}

sub not-staged-row(@unstaged --> Array) is export {
    [phrase('status.not-staged-row.not-staged'), "{@unstaged.join(', ')} edited", phrase('status.not-staged-row.no-part-of-this', unstaged => @unstaged.join(' '))];
}

#| A change to what the software promises, said with the gate's verdict.
sub changes-a-commitment(Int $changes, Int $protections, Str $outcome --> Str) is export {
    phrase('status.changes-a-commitment', changes => counted($changes, 'change'), protections => $protections, outcome => $outcome);
}

#| A change that leaves every commitment alone, and what it touches: by
#| name when a few, else how many (iz4 review --offline --staged lists them).
sub no-commitment-changed(@touched --> Str) is export {
    phrase('status.no-commitment-changed.no-commitment-changed') ~ do given +@touched {
        when 0    { '' }
        when 1..3 { phrase('status.no-commitment-changed.touches', touched => @touched.join(', ')) }
        default   { phrase('status.no-commitment-changed.touches-by-their-words', names => $_) }
    };
}

#| What is actually enforced at a commit, for each state of the hook.
#| They are Lists, so a screen that pads its rows works on a copy.
sub commits-row() is export { %(
    enforce  => ('commits', 'checked', phrase('status.commits-row.the-commit-hook-asks')),
    advisory => ('commits', phrase('status.commits-row.reported-not-held'), phrase('status.commits-row.iz-gate-install-enforce')),
    none     => ('commits', phrase('status.commits-row.not-checked'), phrase('status.commits-row.no-commit-hook-runs')),
) }

sub nothing-wired(Str $version, Bool :$installed --> Array) is export {
    ['agents', phrase('status.nothing-wired.nothing-wired'), $installed ?? phrase('status.nothing-wired.is-installed-iz-install', version => $version) !! phrase('status.nothing-wired.is-not-installed')];
}

sub agents-wired(Str $level, $version --> Array) is export {
    ['agents', $level ~ ($version ?? phrase('status.agents-wired.via', version => $version) !! phrase('status.agents-wired.hooks-an-earlier-iz')), phrase('status.agents-wired.iz-agent-status-has')];
}

sub checked-just-now(Int $tests, $seconds --> Array) is export {
    ['checked', phrase('status.checked-just-now', tests => counted($tests, 'test'), seconds => $seconds), ''];
}

sub checked-earlier(Int $tests, Str $when --> Array) is export {
    ['checked', "{counted($tests, 'test')}, $when", phrase('status.checked-earlier')];
}

sub nothing-ran(--> Array) is export { ['checked', phrase('status.nothing-ran'), '--no-checks'] }
