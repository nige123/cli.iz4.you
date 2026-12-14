# What a person does with one promise once it is in the IZ4: say when it
# applies and what it protects, establish it, let it explore, withdraw it.
unit module IZ4::Command::Promise;

use IZ4;
use IZ4::Document;
use IZ4::Coach;
use IZ4::Help;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;
use IZ4::CLI::Marks;

#| Say when a promise applies: its WHEN.
sub when-command(Str $which, Str $text, Str :$file) is export {
    my $path = resolve-target($file);
    my $id = set-reach($path, $which, $text);
    answer('when', $id, [pretty("  ✓ $id now applies when: $text")], [next-line('iz4 show invariant ' ~ $id.split('.')[0])]);
    0;
}

#| Say whose what a promise protects: its PROTECTS.
sub protects-command(Str $which?, Str $text?, Str :$file, Bool :$replace = False) is export {
    my $path = resolve-target($file);
    cards-of($path);
    my $name = display-name($path);
    user-error("iz4 protects needs a promise's name and whose what it protects: iz4 protects owner-adjusted 'a customer\'s money'")
        unless $which.defined && $text.defined;
    my $id = which-invariant($path, $which);
    user-error("no invariant '$which' in $name; 'iz4 invariants --brief' lists the names")
        unless is-foundation-id($id) || check-doc($path).invariant($id).defined;
    if assess-because(check-doc($path).invariant($id).?text // '', $text) eq 'circular' && !$replace {
        user-error("that restates ALWAYS. What must not be defeated: which person, and what of theirs?\n(--replace sets it anyway)");
    }
    set-because($path, $id, $text, :$replace);
    answer('protects', $id, [pretty("  ✓ PROMISE $id now protects: $text")], [next-line('iz4 show invariant ' ~ $id.split('.')[0])]);
    0;
}

#| What each promise requires of a change, and with it what is checked.
#| 'iz4 establish NAME' when its words are agreed: from then on a change
#| waits for a signed yes and a failing linked test holds the commit.
#| 'iz4 explore NAME' lets its words move again while it settles; lowering
#| is itself a change the gate asks about at commit time.  With no name,
#| each says where every invariant stands.
sub governance-command(Str $stage, Str $which, Str $file) is export {
    my $path = resolve-target($file);
    my $doc  = check-doc($path);
    my $name = display-name($path);
    user-error("$name: {$doc.errors[0].message}") if $doc.form eq 'earlier';
    my @own = $doc.invariants.grep(*.id.defined);
    without $which {
        my @x = @own.grep(*.exploring); my @e = @own.grep({ !.exploring });
        calm(:command($stage eq 'established' ?? 'establish' !! 'explore'), "$name, " ~ (!@own ?? 'no promises of its own yet' !! @own == 1 ?? (@e ?? 'its one promise established' !! 'its one promise exploring') !! @e == @own ?? "all {+@own} established" !! @x == @own ?? "all {+@own} exploring" !! "{+@e} established, {+@x} exploring"),
             |(@x ?? ("Exploring, so a change to its words waits for nobody and a failing linked test warns: {@x.map(*.id).join(', ')}.",) !! ()),
             |(@e ?? ("Established, so a change waits for your signed yes and a failing linked test holds the commit: {@e.map(*.id).join(', ')}.",) !! ()),
             :next([|(@x ?? ('establish NAME' => 'when a promise is agreed',) !! ()), |(@e ?? ('explore NAME' => 'to let one move again while it settles',) !! ())]));
        return 0;
    }
    my $inv = pick-invariant($doc, $which);
    my $now = set-governance($path, $inv.id, $stage);
    my $cmd = $stage eq 'established' ?? 'establish' !! 'explore';
    if $now eq 'unchanged' { calm("{$inv.id} is already $stage", :command($cmd), :next(['status' => 'where everything stands'])); return 0 }
    if $stage eq 'established' {
        calm("{$inv.id} is established", :command<establish>,
             'From now on a change to its words waits for your signed yes, and a failing linked test holds the commit.',
             'Its card says so: CHANGES REQUIRE signed human approval for the exact change; CHECKED WITH linked tests; failures block commit.',
             :next(['test' => 'writes the test that is missing, if any', 'status' => 'where everything stands']));
    }
    else {
        calm("{$inv.id} is exploring", :command<explore>,
             'Its words may change without approval while it settles, and a failing linked test warns rather than holds. The promise as written still applies.',
             'Asking less of an invariant is itself a change: commit it, and the gate asks you once.',
             :next(['establish ' ~ $which => 'when its words are agreed']));
    }
    0;
}

#| Take a project invariant out, on a person's say-so.  The name is
#| retired for good; Git keeps the words.  The foundation cannot be
#| withdrawn.  Scripts pass --force in place of the question.
sub withdraw-command(Str $which, Str :$file, Bool :$force = False, Bool :$keep-tests = False) is export {
    my $path = resolve-target($file);
    my $name = display-name($path);
    my $id   = which-invariant($path, $which);
    my $h    = heading-of(check-doc($path));
    # what cannot happen is said first, before anything is shown
    my $known = is-foundation-id($id) || check-doc($path).invariant($id).defined;
    user-error("withdrawing an invariant needs a person: run this on a terminal (a script passes --force)")
        if $known && !is-foundation-id($id) && !$force && !interactive();
    withdraw-invariant($path, $id) if is-foundation-id($id);   # refuses, saying why, and writes nothing
    head('withdraw', $id);
    mark-held($path);
    print pretty(invariant-text($path, $id)) unless is-foundation-id($id);   # the refusal below says why for the foundation
    # What goes with it is worked out, and shown, before anyone is asked.
    my $present = !is-foundation-id($id) && check-doc($path).invariant($id).defined;
    my %tests = $present ?? withdrawal-tests($path, check-doc($path), $id) !! %( remove => [], shared => [], unsaved => [] );
    my @remove = $keep-tests ?? () !! @(%tests<remove>);
    my @kept   = $keep-tests ?? @(%tests<remove>) !! ();
    unless $force || !$present {
        user-error("withdrawing an invariant needs a person: run this on a terminal (a script passes --force)")
            unless interactive();
        say "Withdrawing retires the name $id for good (never reused) and takes the words out of $name; Git keeps them.";
        if @remove {
            say "Its tests go with it: a test for an invariant that is gone protects nothing. Git keeps these too:";
            say "  $_" for @remove;
        }
        my $answer = yes-no(ask("Withdraw $h $id" ~ (@remove ?? " and remove {+@remove == 1 ?? 'that test' !! "those {+@remove} tests"}" !! '') ~ "? [y/N] ") // '', :default(False));
        unless $answer { say "$h $id stays" ~ (@remove ?? ', and so do its tests.' !! '.'); return 0 }
    }
    my $inv = withdraw-invariant($path, $id);
    say '';
    say pretty("  ✓ Withdrew $h $id from $name: {$inv.text}");
    my @gone = remove-tests($path.parent, @remove);
    if @gone {
        say "  Removed {+@gone == 1 ?? 'the test' !! "the {+@gone} tests"} that existed only for it:";
        say "    $_" for @gone;
    }
    my @next;
    for @(%tests<shared>) -> ($f, @also) {
        say "  Left $f: it also names {@also.join(', ')}.";
        @next.push("take what was about $id out of $f; the rest of it still protects {@also.join(', ')}");
    }
    for @(%tests<unsaved>) -> $f {
        say "  Left $f: Git does not hold it as it is, so removing it would lose it for good.";
        @next.push("delete $f yourself if it was only for $id, or commit it first");
    }
    @next.push("delete or re-home $_: it was only for $id (kept because of --keep-tests)") for @kept;
    @next.push("git add -A && git commit -m 'Withdraw $id: ...'  (say why, so the history explains it)");
    say '';
    say-next(@next, :then('iz4 check'));
    0;
}
