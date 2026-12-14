# When an invariant's test fails, the software and the IZ4 disagree, and
# only a person knows which is right.
unit module IZ4::Command::Settle;

use IZ4;
use IZ4::Git;
use IZ4::Coach;
use IZ4::Help;
use IZ4::Evidence;
use IZ4::Launcher;
use IZ4::Assist;
use IZ4::CLI::Talk;

#| An invariant's test fails: the software and the IZ4 disagree, and only
#| the person knows which is right.  One invariant at a time, one question
#| at a time.  True when the IZ4 was brought into line and staged, so the
#| change can be put to them; False when they will fix the software, or
#| gave no answer.  Nothing is decided for them.
sub settle-failed(IO::Path $root, @failed --> Bool) is export {
    my $path = $root.add(ROOT-NAME);
    my $changed = False;
    for @failed -> %c {
        my $doc = check-doc($path);
        my @own = %c<invariants>.grep({ $doc.invariant($_).defined });
        unless @own {
            say "{%c<file>} fails, and it stands for the foundation ({%c<invariants>.join(', ')}): that part is the software's to put right.";
            return False;
        }
        for @own -> $id {
            my $inv = $doc.invariant($id);
            say '';
            say pretty("The software and the IZ4 disagree about $id.");
            say '';
            # the promise as its card says it: the heading and the three fields of intention
            my @card = invariant-text($path, $id).lines;
            my $cut  = @card.elems;                   # up to the blank line after PROTECTS: what it requires is not the question here
            my $seen-protects = False;
            for @card.kv -> $i, $l {
                $seen-protects = True if $l ~~ / ^ \h* 'PROTECTS' /;
                if $seen-protects && $l.trim eq '' { $cut = $i; last }
            }
            print pretty(@card[0 ..^ $cut].join("\n") ~ "\n");
            say '';
            say pretty("✗ {%c<file>} fails");
            # what the test said, one line each; its 'not ok' lines first
            my @said = (%c<detail> // '').split(' | ').map(*.trim).grep(* ne '');
            my @loud = @said.grep({ .starts-with('not ok') || .contains('Failed test') });
            say "    $_" for (@loud || @said).head(4);
            say '';
            say 'Which is right?';
            say '  s  the promise: the software should keep it, and I will fix the software';
            say '  i  the software: bring the promise up to date';
            say '  w  neither needs it any more: withdraw the promise';
            my $a = '';
            for ^3 {
                my $said = ask('[s/i/w] ');
                last without $said;
                $a = $said.trim.lc.substr(0, 1);
                last if $a eq any(<s i w>);
                say 'Type s, i or w.';
            }
            given $a {
                when 'i' {
                    my $draft = agent-reachable()
                        ?? (try { say "Asking {agent-label()} what is true of the software now ..."; agent-reword($root, :$id, text => $inv.text, because => ($inv.because // ''), failure => (%c<detail> // '')) })
                        !! Str;
                    say '';
                    if $draft.defined { say 'It could say:'; say "  $draft" }
                    my $said = ask($draft.defined ?? "Enter keeps that; or type the words you mean.\n> " !! "What should it say now?\n> ");
                    return False without $said;
                    my $words = $said.trim eq '' ?? ($draft // '') !! $said.trim;
                    if $words eq '' { say 'No words, so nothing changed.'; return False }
                    revise-invariant($path, $id, $words);
                    git($path, 'add', '--', ROOT-NAME);
                    say '';
                    say pretty("✓ $id now says: $words");
                    # its test checked the old words
                    my $only-this = !$doc.invariants.grep({ .id.defined && .id ne $id && names-identity(($root.add(%c<file>).slurp), .id) });
                    if $only-this && yes-no(ask("{%c<file>} checks the old words. Take it out, so a new one can be written ('iz4 test')? [Y/n] "), :default) {
                        git($path, 'rm', '-q', '-f', '--', %c<file>);
                        say "Removed {%c<file>}.";
                    }
                    $changed = True;
                }
                when 'w' {
                    my %t = withdrawal-tests($path, $doc, $id);
                    withdraw-invariant($path, $id);
                    git($path, 'add', '--', ROOT-NAME);
                    for remove-tests($root, %t<remove>) { git($path, 'add', '-A', '--', $_); say "Removed $_." }
                    say '';
                    say pretty("✓ $id is withdrawn; its name is retired, and Git keeps its words.");
                    $changed = True;
                }
                when 's' {
                    # the one answer that keeps a promise: say so, and say plainly that the software has not caught up yet
                    say '';
                    say pretty("✓ You kept $id. The promise stands; the software has to catch up.");
                    say "  Fix it and commit again: {%c<file>} will say when it holds.";
                    return False;
                }
                default { say 'No answer, so nothing changed.'; return False }
            }
        }
    }
    $changed;
}
