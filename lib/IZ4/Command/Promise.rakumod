# What a person does with one promise once it is in the IZ4: say when it
# applies and what it protects, establish it, let it explore, withdraw it.
unit module IZ4::Command::Promise;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Intent::Coach;
use IZ4::CLI::Help;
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
    user-error("iz4 protects needs a promise's name and whose what it protects: iz4 protects owner-adjusted 'a customer\'s money'")
        unless $which.defined && $text.defined;

    my $id  = which-invariant($path, $which);
    my $inv = check-doc($path).invariant($id);
    user-error("no invariant '$which' in {display-name($path)}; 'iz4 invariants --brief' lists the names")
        unless is-foundation-id($id) || $inv.defined;
    user-error("that restates ALWAYS. What must not be defeated: which person, and what of theirs?\n(--replace sets it anyway)")
        if !$replace && assess-because($inv.?text // '', $text) eq 'circular';

    set-because($path, $id, $text, :$replace);
    answer('protects', $id, [pretty("  ✓ PROMISE $id now protects: $text")], [next-line('iz4 show invariant ' ~ $id.split('.')[0])]);
    0;
}

# ------------------------------------------------------------ establish, explore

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
    my $command = $stage eq 'established' ?? 'establish' !! 'explore';
    return say-where-each-stands($doc, :$name, :$command) without $which;

    my $inv = pick-invariant($doc, $which);
    if set-governance($path, $inv.id, $stage) eq 'unchanged' {
        calm("{$inv.id} is already $stage", :$command, :next(['status' => 'where everything stands']));
        return 0;
    }
    $stage eq 'established' ?? say-it-is-established($inv.id) !! say-it-is-exploring($inv.id, $which);
    0;
}

sub say-it-is-established(Str $id) {
    calm("$id is established", :command<establish>,
         'From now on a change to its words waits for your signed yes, and a failing linked test holds the commit.',
         'Its card says so: CHANGES REQUIRE signed human approval for the exact change; CHECKED WITH linked tests; failures block commit.',
         :next(['test' => 'writes the test that is missing, if any', 'status' => 'where everything stands']));
}

sub say-it-is-exploring(Str $id, Str $which) {
    calm("$id is exploring", :command<explore>,
         'Its words may change without approval while it settles, and a failing linked test warns rather than holds. The promise as written still applies.',
         'Asking less of an invariant is itself a change: commit it, and the gate asks you once.',
         :next(['establish ' ~ $which => 'when its words are agreed']));
}

#| With no name: which promises are exploring and which are established.
sub say-where-each-stands(IZ4::Intent::Document $doc, Str :$name!, Str :$command! --> Int) {
    my @own         = $doc.invariants.grep(*.id.defined);
    my @exploring   = @own.grep(*.exploring);
    my @established = @own.grep({ !.exploring });
    my @body;
    @body.push: "Exploring, so a change to its words waits for nobody and a failing linked test warns: {@exploring.map(*.id).join(', ')}."
        if @exploring;
    @body.push: "Established, so a change waits for your signed yes and a failing linked test holds the commit: {@established.map(*.id).join(', ')}."
        if @established;
    my @next;
    @next.push: 'establish NAME' => 'when a promise is agreed' if @exploring;
    @next.push: 'explore NAME' => 'to let one move again while it settles' if @established;
    calm(:$command, "$name, {how-they-stand(@own)}", |@body, :@next);
    0;
}

sub how-they-stand(@own --> Str) {
    my $established = +@own.grep({ !.exploring });
    my $exploring   = @own - $established;
    return 'no promises of its own yet' unless @own;
    return 'its one promise ' ~ ($established ?? 'established' !! 'exploring') if @own == 1;
    return "all {+@own} established" if $established == @own;
    return "all {+@own} exploring"   if $exploring == @own;
    "$established established, $exploring exploring";
}

# ------------------------------------------------------------ withdraw

#| Take a project invariant out, on a person's say-so.  The name is
#| retired for good; Git keeps the words.  The foundation cannot be
#| withdrawn.  Scripts pass --force in place of the question.
sub withdraw-command(Str $which, Str :$file, Bool :$force = False, Bool :$keep-tests = False) is export {
    my $path = resolve-target($file);
    my $name = display-name($path);
    my $id   = which-invariant($path, $which);

    # what cannot happen is said first, before anything is shown
    withdraw-invariant($path, $id) if is-foundation-id($id);   # refuses, saying why, and writes nothing
    my $present = check-doc($path).invariant($id).defined;
    user-error("withdrawing an invariant needs a person: run this on a terminal (a script passes --force)")
        if $present && !$force && !interactive();

    head('withdraw', $id);
    mark-held($path);
    print pretty(invariant-text($path, $id));

    # What goes with it is worked out, and shown, before anyone is asked.
    my %tests  = $present ?? withdrawal-tests($path, check-doc($path), $id) !! %( remove => [], shared => [], unsaved => [] );
    my @remove = $keep-tests ?? () !! @(%tests<remove>);
    my @kept   = $keep-tests ?? @(%tests<remove>) !! ();
    return 0 unless $force || !$present || agrees-to-withdraw($id, :$name, :@remove);

    my $inv = withdraw-invariant($path, $id);
    say '';
    say pretty("  ✓ Withdrew PROMISE $id from $name: {$inv.text}");
    say-tests-removed(remove-tests($path.parent, @remove));
    my @next = |say-tests-left(%tests, $id),
               |@kept.map({ "delete or re-home $_: it was only for $id (kept because of --keep-tests)" }),
               "git add -A && git commit -m 'Withdraw $id: ...'  (say why, so the history explains it)";
    say '';
    say-next(@next, :then('iz4 check'));
    0;
}

#| Say what goes with the promise, then ask.  True on a yes.
sub agrees-to-withdraw(Str $id, Str :$name!, :@remove --> Bool) {
    say "Withdrawing retires the name $id for good (never reused) and takes the words out of $name; Git keeps them.";
    if @remove {
        say "Its tests go with it: a test for an invariant that is gone protects nothing. Git keeps these too:";
        say "  $_" for @remove;
    }
    my $and-its-tests = @remove ?? " and remove {+@remove == 1 ?? 'that test' !! "those {+@remove} tests"}" !! '';
    return True if yes-no(ask("Withdraw PROMISE {$id}{$and-its-tests}? [y/N] ") // '', :default(False));
    say "PROMISE $id stays" ~ (@remove ?? ', and so do its tests.' !! '.');
    False;
}

sub say-tests-removed(@gone) {
    return unless @gone;
    say "  Removed {+@gone == 1 ?? 'the test' !! "the {+@gone} tests"} that existed only for it:";
    say "    $_" for @gone;
}

#| Say which tests stay, each with why.  Returns what is left for a person
#| to do about them.
sub say-tests-left(%tests, Str $id --> List) {
    my @next;
    for @(%tests<shared>) -> ($file, @also) {
        say "  Left $file: it also names {@also.join(', ')}.";
        @next.push("take what was about $id out of $file; the rest of it still protects {@also.join(', ')}");
    }
    for @(%tests<unsaved>) -> $file {
        say "  Left $file: Git does not hold it as it is, so removing it would lose it for good.";
        @next.push("delete $file yourself if it was only for $id, or commit it first");
    }
    @next.List;
}
