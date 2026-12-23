# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 status' says, in its own words.  The sentences live here, apart
# from the logic that chooses them, so they can be read and rewritten as
# writing: lib/IZ4/Command/Status/Standing.rakumod finds out where things
# stand and decides which one is said.  A sentence with something in it is
# a sub named for the moment it is said; a sentence that never changes is a
# constant.
unit module IZ4::Command::Status::Words;

use IZ4::CLI::Talk;

# ------------------------------------------------------------ when, and how settled

#| How long ago, in a person's words.
sub ago(Str $iso --> Str) is export {
    my $then = try DateTime.new($iso);
    return 'earlier' without $then;
    my $seconds = (DateTime.now - $then).Int;
    return counted($seconds, 'second') ~ ' ago'              if $seconds < 60;
    return counted(($seconds / 60).Int, 'minute') ~ ' ago'   if $seconds < 3600;
    return counted(($seconds / 3600).Int, 'hour') ~ ' ago'   if $seconds < 86400;
    counted(($seconds / 86400).Int, 'day') ~ ' ago';
}

#| How settled a project's promises are, in a word or two.
sub how-settled(Int $own, Int $exploring --> Str) is export {
    return 'no promises of its own yet' unless $own;
    return 'exploring'   if $exploring == $own;
    return 'established' unless $exploring;
    "{$own - $exploring} of $own established";
}

# ------------------------------------------------------------ what shows each invariant

#| What one run of a test showed, as the row beside an invariant says it.
sub outcome-in-words(%check --> Str) is export {
    given %check<outcome> {
        when 'passed' { (%check<alongside> // '') eq 'failed' ?? 'passed alone, failed beside the others' !! 'passed' }
        when 'failed' { 'FAILED' }
        default       { "not run ($_)" }
    }
}

#| What a change to this invariant requires, where that is worth a word.
sub how-it-is-governed($inv --> Str) is export {
    return $inv.exploring ?? '; exploring' !! '' if $inv.card;
    $inv.protection ?? "; {$inv.protection}" !! '';      # a file in an earlier form
}

#| The tests that ran for an invariant, each with what it showed.
sub tests-in-words(@tests --> Str) is export {
    @tests.map({ "{.<file>} {outcome-in-words($_)}" }).join(', ');
}

#| What stands behind an invariant when none of its tests ran.
sub evidence-without-a-run(Str $state, Str $files, Bool :$checks-wanted --> Str) is export {
    given $state {
        when 'named' { ($checks-wanted ?? 'named by ' !! 'not checked; named by ') ~ $files }
        when 'none'  { 'no test yet' }
        default      { "a $_ test, not yet real" }
    }
}

# ------------------------------------------------------------ the next steps that are sentences

#| A failing test is never a reason to send anyone to approve: the promise
#| stands as written until a person changes it.
sub make-it-pass(%check --> Str) is export {
    "make {%check<file>} pass   ({%check<invariants>.join(', ')} is broken; the promise stands as written)";
}

sub run-them-one-at-a-time(Int $collided --> Str) is export {
    "git config iz4.jobs 1   ({counted($collided, 'test')} failed beside the others and passed alone: run them one at a time)";
}

# ------------------------------------------------------------ the screen

constant FOUNDATION-HELD       is export = 'held, word for word';
constant NONE-OF-YOUR-OWN      is export = 'none of your own yet';
constant NEVER-SAID-TO-BE-SAFE is export = 'file facts and test results, never that the software is safe';

sub foundation-changed(Str $status --> Str) is export {
    "CHANGED: $status; iz4 foundation restore puts it back";
}

sub file-errors(Int $errors --> Str) is export { "$errors errors; iz4 check lists them" }

sub unseen-changes(Int $unseen --> Str) is export {
    "$unseen exploring change{s-for($unseen)} no person has seen yet";
}

#| The heading row over the invariants: how many, and how many held.
sub invariants-summary(Int $own, Int $percent, Int $held, %count --> Str) is export {
    my $others = <promised broken unknown>.grep({ %count{$_} }).map({ ", {%count{$_}} $_" }).join;
    "$own of your own: $percent% held ($held)" ~ $others;
}

#| When every one of them held, it is said plainly, last.
sub all-of-them-held(Int $own, Bool :$ran --> Str) is export {
    "All held: $own of $own invariants by their tests"
        ~ ($ran ?? ' just now' !! ' at the last run') ~ ', and the foundation word for word.';
}

# ------------------------------------------------------------ the table of the work

sub staged-files(Int $staged --> Str) is export {
    $staged ?? "{counted($staged, 'file')} staged" !! 'nothing staged';
}

sub not-staged-row(@unstaged --> Array) is export {
    ['not staged', "{@unstaged.join(', ')} edited", "no part of this change yet: git add {@unstaged.join(' ')}"];
}

#| A change to what the software promises, said with the gate's verdict.
sub changes-a-commitment(Int $changes, Int $protections, Str $outcome --> Str) is export {
    "{counted($changes, 'change')} to what it promises, $protections to a protection: $outcome";
}

#| A change that leaves every commitment alone, and what it touches: by
#| name when a few, else how many (iz4 review --offline --staged lists them).
sub no-commitment-changed(@touched --> Str) is export {
    'no commitment changed' ~ do given +@touched {
        when 0    { '' }
        when 1..3 { "; touches {@touched.join(', ')}" }
        default   { "; touches $_ by their words" }
    };
}

#| What is actually enforced at a commit, for each state of the hook.
#| They are Lists, so a screen that pads its rows works on a copy.
constant COMMITS-ROW is export = %(
    enforce  => ('commits', 'checked', 'the commit hook asks you before a promise changes'),
    advisory => ('commits', 'reported, not held', 'iz4 gate install --enforce makes the hook wait for you'),
    none     => ('commits', 'not checked', 'no commit hook runs the gate here: iz4 gate install --enforce'),
);

sub nothing-wired(Str $version, Bool :$installed --> Array) is export {
    ['agents', 'nothing wired', $installed ?? "321 $version is installed: 321 iz4 install" !! '321 is not installed'];
}

sub agents-wired(Str $level, $version --> Array) is export {
    ['agents', $level ~ ($version ?? ", via 321 $version" !! ', hooks an earlier iz4 wrote'), 'iz4 agent status has the detail'];
}

sub checked-just-now(Int $tests, $seconds --> Array) is export {
    ['checked', "{counted($tests, 'test')} just now, {$seconds}s", ''];
}

sub checked-earlier(Int $tests, Str $when --> Array) is export {
    ['checked', "{counted($tests, 'test')}, $when", 'nothing has changed since; --recheck runs them again'];
}

sub nothing-ran(--> Array) is export { ['checked', 'nothing ran', '--no-checks'] }

# ------------------------------------------------------------ no IZ4 here

constant NO-IZ4-ON-BRIEF is export = "iz4 status: no IZ4 here; 'iz4 init' starts one";
constant NO-IZ4-HERE     is export = 'No IZ4 here';
constant NOTHING-SAYS    is export = 'Nothing in this directory or its parents says what the software is for.';
