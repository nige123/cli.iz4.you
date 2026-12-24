# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 gate: whether a change alters what the software promises, and the
# commit hook that asks.
unit module IZ4::Command::Gate;

use IZ4;
use IZ4::Register;
use IZ4::Gate;
use IZ4::CLI::Help;
use IZ4::CLI::Screen;
use IZ4::CLI::Progress;
use IZ4::CLI::Repository;
use IZ4::CLI::Unseen;
use IZ4::Command::Gate::Screens;
use IZ4::Command::Gate::Words;
use IZ4::Words;

sub gate-install-command(Bool :$enforce = False, Bool :$force = False, Str :$file) is export {
    my $state = install-gate-hook(resolve-target($file), :$enforce, :$force);
    say the-hook-is-installed($state, :enforced($enforce));
    0;
}

sub gate-command(Str :$base, Str :$candidate, Bool :$enforce, Bool :$json, Bool :$checks, Int :$timeout, Str :$check-cmd,
                 Str :$approval, Str :$approvers, Str :$file, Bool :brief($asked-brief) = False, Bool :$ask = False, Bool :$verbose = False --> Int) is export {
    my $root = gate-root($file);
    # Run by Git as a commit hook, the gate speaks as a hook does whatever
    # the hook's own text asks for: silent when nothing needs a person,
    # short when something does.  Git sets GIT_INDEX_FILE for a hook.
    my $as-a-hook = $enforce && !$json && !$candidate.defined && (%*ENV<GIT_INDEX_FILE> // '') ne '';
    my $brief     = $asked-brief || $as-a-hook;

    # the title first, so the screen begins with it and the tests' bar runs under it
    my $titled = !$json && !$brief && pretty-on();
    my $what   = what-was-judged($candidate);
    if $titled {
        say Screen.new(:command<gate>, :context($what)).title-line;
        say '';
    }

    my %result;
    my $failure;
    try {
        %result = run-gate($root, :staged(!$candidate.defined), :$base, :$candidate, :$enforce, :$checks, :$timeout,
                           :check-cmd(check-command-for($root.add(ROOT-NAME), $check-cmd)),
                           :approval-file($approval.defined ?? $approval.IO !! IO::Path),
                           :approvers($approvers.defined ?? $approvers.IO !! IO::Path),
                           # a hook at a terminal shows the one wiped line while tests run; a pipe gets nothing
                           :progress($json || ($brief && !$*OUT.t) ?? Callable !! check-progress()));
        CATCH { default { $failure = $_ } }
    }
    note-unseen($root, %result) if %result and not $candidate.defined;
    return say-it-could-not-run($failure.message, :$enforce, :$json) with $failure;

    given form-of(:$json, :$brief) {
        when 'json'  { say json-encode(%result) }
        when 'brief' { say-it-as-a-hook(%result, $root, :asks-next($ask && $enforce)) }
        default      { say-it-as-a-screen(%result, $root, :$candidate, :$enforce, :$verbose, :$what, :$titled) }
    }
    %result<exit_code>;
}

#| The check could not complete, which is never a pass.
sub say-it-could-not-run(Str $why, Bool :$enforce, Bool :$json --> Int) {
    my %result =
        schema    => GATE-SCHEMA,
        outcome   => 'error',
        mode      => ($enforce ?? 'enforce' !! 'advisory'),
        detail    => $why,
        exit_code => 1,
        next      => (phrase('gate-screen.fix-and-gate-again'),).List;
    if $json {
        say json-encode(%result);
        return 1;
    }
    note phrase('gate-screen.the-gate-failed', why => $why);
    note phrase('gate-screen.not-a-pass');
    1;
}

#| As a commit hook: silent when nothing needs a person, short when
#| something does.
#| Whether a person is at the terminal and the hook asks them next, so
#| 'iz4 approve' shows the change once, not twice.
sub approve-shows-it-next(%result, Bool :$asks-next --> Bool) {
    return False unless $asks-next;
    return False unless %result<outcome> eq any(<agreement-required blocked>);
    return False unless $*ERR.t;
    '/dev/tty'.IO.r;
}

sub say-it-as-a-hook(%result, IO::Path $root, Bool :$asks-next) {
    # nothing for a person to do, so nothing is said, unless something is worth a line
    if %result<outcome> eq 'pass' {
        my $line = brief-line(%result);
        say $line if $line ne '';
        return;
    }
    return if approve-shows-it-next(%result, :$asks-next);
    print hold-screen(%result, (try check-doc($root.add(ROOT-NAME)))).screen;
}

#| For a person who ran it: a pass is one line; --verbose, and anything a
#| person must act on, is the whole screen.
sub say-it-as-a-screen(%result, IO::Path $root, Str :$candidate, Bool :$enforce, Bool :$verbose, Str :$what!, Bool :$titled) {
    my $again = 'iz4 gate' ~ ($candidate.defined ?? " --candidate=$candidate" !! ' --staged') ~ ($enforce ?? ' --enforce' !! '');
    my $doc   = try check-doc($root.add(ROOT-NAME));
    my $sc = ($verbose ?? Screen !! gate-pass-screen(%result, :$what))
        // gate-screen(%result, :$again, :$what, :domain(($doc andthen .domain) // ''), :order(($doc andthen .invariants.map(*.id).grep(*.defined)) // ()));
    # on a terminal the title went first, so the outcome opens the body; in a pipe the title carries it
    print $sc.screen(:title(!$titled));
}
