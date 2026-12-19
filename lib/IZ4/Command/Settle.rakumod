# When an invariant's test fails, the software and the IZ4 disagree, and
# only a person knows which is right.
unit module IZ4::Command::Settle;

use IZ4::Settings;
use IZ4;
use IZ4::Git;
use IZ4::Intent::Coach;
use IZ4::CLI::Help;
use IZ4::Gate::Evidence;
use IZ4::Agents::Launcher;
use IZ4::Agents::Assist;
use IZ4::CLI::Talk;

#| An invariant's test fails: the software and the IZ4 disagree, and only
#| the person knows which is right.  One invariant at a time, one question
#| at a time.  True when the IZ4 was brought into line and staged, so the
#| change can be put to them; False when they will fix the software, or
#| gave no answer.  Nothing is decided for them.
sub settle-failed(IO::Path $root, @failed --> Bool) is export {
    for @failed -> %check {
        return False unless settle-one-test($root, %check);
    }
    so @failed;
}

#| One failing test: each invariant of the project's own that it names is
#| put to the person.  False as soon as one is left as it is.
sub settle-one-test(IO::Path $root, %check --> Bool) {
    my $doc = check-doc($root.add(ROOT-NAME));
    my @own = %check<invariants>.grep({ $doc.invariant($_).defined });
    unless @own {
        say "{%check<file>} fails, and it stands for the foundation ({%check<invariants>.join(', ')}): that part is the software's to put right.";
        return False;
    }
    for @own -> $id {
        return False unless settle-one-invariant($root, $doc, %check, $id);
    }
    True;
}

#| True when the IZ4 changed to match the software; False when the promise
#| stands, or there was no answer.
sub settle-one-invariant(IO::Path $root, $doc, %check, Str $id --> Bool) {
    show-the-disagreement($root.add(ROOT-NAME), %check, $id);
    do given which-is-right() {
        when 'i' { bring-the-promise-up-to-date($root, $doc, %check, $id) }
        when 'w' { withdraw-the-promise($root, $doc, $id) }
        when 's' { keep-the-promise(%check, $id) }
        default  { say 'No answer, so nothing changed.'; False }
    }
}

# ------------------------------------------------------------ the question

sub show-the-disagreement(IO::Path $path, %check, Str $id) {
    say '';
    say pretty("The software and the IZ4 disagree about $id.");
    say '';
    print pretty(the-promise-as-its-card-says-it($path, $id).join("\n") ~ "\n");
    say '';
    say pretty("✗ {%check<file>} fails");
    say "    $_" for what-the-test-said(%check).head(TEST-LINES-SHOWN);
    say '';
}

#| The heading and the three fields of intention: the card up to the blank
#| line after PROTECTS.  What a change requires is not the question here.
sub the-promise-as-its-card-says-it(IO::Path $path, Str $id --> List) {
    my @card = invariant-text($path, $id).lines;
    my $cut  = @card.elems;
    my $seen-protects = False;
    for @card.kv -> $i, $line {
        $seen-protects = True if $line ~~ / ^ \h* 'PROTECTS' /;
        next unless $seen-protects && $line.trim eq '';
        $cut = $i;
        last;
    }
    @card[0 ..^ $cut].List;
}

#| What the test said, one line each; its 'not ok' lines first.
sub what-the-test-said(%check --> List) {
    my @said = (%check<detail> // '').split(' | ').map(*.trim).grep(* ne '');
    my @loud = @said.grep({ .starts-with('not ok') || .contains('Failed test') });
    (@loud || @said).List;
}

#| s, i or w; anything else after three tries is no answer.
sub which-is-right(--> Str) {
    say 'Which is right?';
    say '  s  the promise: the software should keep it, and I will fix the software';
    say '  i  the software: bring the promise up to date';
    say '  w  neither needs it any more: withdraw the promise';
    my $answer = '';
    for ^3 {
        my $said = ask('[s/i/w] ');
        last without $said;
        $answer = $said.trim.lc.substr(0, 1);
        last if $answer eq any(<s i w>);
        say 'Type s, i or w.';
    }
    $answer;
}

# ------------------------------------------------------------ the three answers

#| The one answer that keeps a promise: say so, and say plainly that the
#| software has not caught up yet.
sub keep-the-promise(%check, Str $id --> Bool) {
    say '';
    say pretty("✓ You kept $id. The promise stands; the software has to catch up.");
    say "  Fix it and commit again: {%check<file>} will say when it holds.";
    False;
}

sub withdraw-the-promise(IO::Path $root, $doc, Str $id --> Bool) {
    my $path  = $root.add(ROOT-NAME);
    my %tests = withdrawal-tests($path, $doc, $id);
    withdraw-invariant($path, $id);
    git($path, 'add', '--', ROOT-NAME);
    for remove-tests($root, %tests<remove>) {
        git($path, 'add', '-A', '--', $_);
        say "Removed $_.";
    }
    say '';
    say pretty("✓ $id is withdrawn; its name is retired, and Git keeps its words.");
    True;
}

#| The promise is reworded to what is true of the software now, in the
#| person's words: an agent may draft them, and Enter keeps the draft.
sub bring-the-promise-up-to-date(IO::Path $root, $doc, %check, Str $id --> Bool) {
    my $path  = $root.add(ROOT-NAME);
    my $draft = what-an-agent-would-say($root, $doc.invariant($id), %check, $id);
    say '';
    if $draft.defined {
        say 'It could say:';
        say "  $draft";
    }
    my $said = ask($draft.defined ?? "Enter keeps that; or type the words you mean.\n> " !! "What should it say now?\n> ");
    return False without $said;
    my $words = $said.trim eq '' ?? ($draft // '') !! $said.trim;
    if $words eq '' {
        say 'No words, so nothing changed.';
        return False;
    }
    revise-invariant($path, $id, $words);
    git($path, 'add', '--', ROOT-NAME);
    say '';
    say pretty("✓ $id now says: $words");
    offer-to-take-out-its-old-test($root, $doc, %check, $id);
    True;
}

#| An agent's wording of what is true now, where an agent can be reached
#| and answers; else nothing, and the person is simply asked.
sub what-an-agent-would-say(IO::Path $root, $promise, %check, Str $id) {
    return Str unless agent-reachable();
    try {
        say "Asking {agent-label()} what is true of the software now ...";
        agent-reword($root, :$id, text => $promise.text, because => ($promise.because // ''), failure => (%check<detail> // ''))
    }
}

#| Its test checked the old words.  Where that test names no other
#| invariant, offer to take it out so a new one can be written.
sub offer-to-take-out-its-old-test(IO::Path $root, $doc, %check, Str $id) {
    my $file = %check<file>;
    my $names-another = so $doc.invariants.grep({ .id.defined && .id ne $id && names-identity(($root.add($file).slurp), .id) });
    return if $names-another;
    return unless yes-no(ask("$file checks the old words. Take it out, so a new one can be written ('iz4 test')? [Y/n] "), :default);
    git($root.add(ROOT-NAME), 'rm', '-q', '-f', '--', $file);
    say "Removed $file.";
}
