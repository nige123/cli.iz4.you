# Copyright Nige Ltd. Author: Nigel Hamilton.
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
use IZ4::Command::Promise::Words;
use IZ4::Words;

#| Say when a promise applies: its WHEN.
sub when-command(Str $which, Str $text, Str :$file) is export {
    my $path = resolve-target($file);
    my $id = set-reach($path, $which, $text);
    answer('when', $id, [pretty(phrase('promise.now-applies-when', id => $id, text => $text))], [next-line('iz4 show invariant ' ~ $id.split('.')[0])]);
    0;
}

#| Say whose what a promise protects: its PROTECTS.
sub protects-command(Str $which?, Str $text?, Str :$file, Bool :$replace = False) is export {
    my $path = resolve-target($file);
    cards-of($path);
    user-error(phrase('promise.protects-needs-two')) unless $which.defined;
    user-error(phrase('promise.protects-needs-two')) unless $text.defined;

    my $id  = which-invariant($path, $which);
    my $inv = check-doc($path).invariant($id);
    user-error(phrase('promise.no-such-invariant', which => $which, file => display-name($path))) if not is-foundation-id($id) and not $inv.defined;
    user-error(phrase('promise.restates-always')) if not $replace and assess-because($inv.?text // '', $text) eq 'circular';

    set-because($path, $id, $text, :$replace);
    answer('protects', $id, [pretty(phrase('promise.now-protects', id => $id, text => $text))], [next-line('iz4 show invariant ' ~ $id.split('.')[0])]);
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
        calm(already($inv.id, $stage), :$command, :next(['status' => phrase('promise.where-everything-stands')]));
        return 0;
    }
    $stage eq 'established' ?? say-it-is-established($inv.id) !! say-it-is-exploring($inv.id, $which);
    0;
}

sub say-it-is-established(Str $id) {
    calm(phrase('promise.is-established', id => $id), :command<establish>, |what-established-means(),
         :next(after-establishing().Array));
}

sub say-it-is-exploring(Str $id, Str $which) {
    calm(phrase('promise.is-exploring', id => $id), :command<explore>, |what-exploring-means(),
         :next(['establish ' ~ $which => phrase('promise.when-its-words-are-agreed')]));
}

#| With no name: which promises are exploring and which are established.
sub say-where-each-stands(IZ4::Intent::Document $doc, Str :$name!, Str :$command! --> Int) {
    my @own         = $doc.invariants.grep(*.id.defined);
    my @exploring   = @own.grep(*.exploring);
    my @established = @own.grep({ !.exploring });
    my @body;
    @body.push: those-exploring(@exploring.map(*.id))     if @exploring;
    @body.push: those-established(@established.map(*.id)) if @established;
    my @next;
    @next.push: 'establish NAME' => phrase('promise.when-a-promise-is-agreed') if @exploring;
    @next.push: 'explore NAME'   => phrase('promise.to-let-one-move')          if @established;
    calm(:$command, "$name, {how-they-stand(+@established, +@exploring)}", |@body, :@next);
    0;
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
    user-error(phrase('promise.withdrawing-needs-a-person')) if $present and no-one-can-agree(:$force);

    head('withdraw', $id);
    mark-held($path);
    print pretty(invariant-text($path, $id));

    # What goes with it is worked out, and shown, before anyone is asked.
    my %tests  = $present ?? withdrawal-tests($path, check-doc($path), $id) !! %( remove => [], shared => [], unsaved => [] );
    my @remove = $keep-tests ?? () !! @(%tests<remove>);
    my @kept   = $keep-tests ?? @(%tests<remove>) !! ();
    return 0 if $present and not withdrawing-is-agreed($id, :$name, :@remove, :$force);

    my $inv = withdraw-invariant($path, $id);
    say '';
    say pretty(phrase('promise.withdrew', id => $id, file => $name, text => $inv.text));
    say-tests-removed(remove-tests($path.parent, @remove));
    my @next = |say-tests-left(%tests, $id),
               |@kept.map({ phrase('promise.re-home', file => $_, id => $id) }),
               phrase('promise.commit-the-withdrawal', id => $id);
    say '';
    say-next(@next, :then('iz4 check'));
    0;
}

#| Say what goes with the promise, then ask.  True on a yes.
#| Whether nobody is here to agree to a withdrawal: no --force, and no
#| person at a terminal.
sub no-one-can-agree(Bool :$force --> Bool) {
    return False if $force;
    not interactive();
}

#| Whether withdrawing goes ahead: --force says so, or the person agrees.
sub withdrawing-is-agreed(Str $id, Str :$name!, :@remove, Bool :$force --> Bool) {
    return True if $force;
    agrees-to-withdraw($id, :$name, :@remove);
}

sub agrees-to-withdraw(Str $id, Str :$name!, :@remove --> Bool) {
    say phrase('promise.retires-the-name', id => $id, file => $name);
    say phrase('promise.its-tests-go-with-it') if @remove;
    say "  $_" for @remove;
    return True if yes-no(ask(withdraw-it($id, +@remove)) // '', :default(False));
    say it-stays($id, +@remove);
    False;
}

sub say-tests-removed(@gone) {
    return unless @gone;
    say tests-removed(+@gone);
    say "    $_" for @gone;
}

#| Say which tests stay, each with why.  Returns what is left for a person
#| to do about them.
sub say-tests-left(%tests, Str $id --> List) {
    my @next;
    for @(%tests<shared>) -> ($file, @also) {
        say left-shared($file, @also);
        @next.push(take-it-out-of($file, $id, @also));
    }
    for @(%tests<unsaved>) -> $file {
        say phrase('promise.left-unsaved', file => $file);
        @next.push(phrase('promise.delete-it-yourself', file => $file, id => $id));
    }
    @next.List;
}
