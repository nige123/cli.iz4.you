# iz4 gate: whether a change alters what the software promises, and the
# commit hook that asks.
unit module IZ4::Command::Gate;

use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::Gate;
use IZ4::Help;
use IZ4::Screen;
use IZ4::CLI::Progress;
use IZ4::CLI::Repository;
use IZ4::CLI::Unseen;
use IZ4::Command::Gate::Screens;

sub gate-install-command(Bool :$install-hook!, Bool :$enforce = False, Bool :$force = False, Str :$file) is export {
    my $path = resolve-target($file);
    my $state = install-gate-hook($path, :$enforce, :$force);
    say "pre-commit hook: $state (" ~ ($enforce
        ?? 'it asks you at the terminal when a commit changes what the software promises, and holds a commit made by a script or an agent until you have answered'
        !! 'advisory: it tells you what a commit changes and never holds one; --enforce makes it wait for your answer') ~ ')';
    0;
}

sub gate-command(Str :$base, Str :$candidate, Bool :$enforce, Bool :$json, Bool :$checks, Int :$timeout, Str :$check-cmd,
                 Str :$approval, Str :$approvers, Str :$file, Bool :brief($asked-brief) = False, Bool :$ask = False, Bool :$verbose = False --> Int) is export {
    {
        my $root = gate-root($file);
        # Run by Git as a commit hook, the gate speaks as a hook does whatever
        # the hook's own text asks for: silent when nothing needs a person,
        # short when something does.  Git sets GIT_INDEX_FILE for a hook.
        my $brief = $asked-brief || ($enforce && !$json && !$candidate.defined && (%*ENV<GIT_INDEX_FILE> // '') ne '');
        # the command that runs one linked test: the flag, then IZ4_CHECK_CMD,
        # then this repository's own 'git config iz4.checkCmd' (in .git/config,
        # outside every tree, so a candidate cannot set it), then the default
        # for the repository's test language
        my $cmd = $check-cmd // do {
            my ($rc, $out, $) = git($root.add(ROOT-NAME), 'config', '--get', 'iz4.checkCmd');
            $rc == 0 && $out.trim ne '' ?? $out.trim !! Str;
        };
        my %r;
        my $failure = Nil;
        # the title first, so the screen begins with it and the tests' bar runs under it
        my $titled = !$json && !$brief && pretty-on();
        my $what = $candidate.defined ?? "candidate $candidate" !! 'the staged change';
        if $titled { say Screen.new(:command<gate>, :context($what)).title-line; say '' }
        try {
            %r = run-gate($root, :staged(!$candidate.defined), :$base, :$candidate, :$enforce, :$checks, :$timeout,
                          :check-cmd($cmd), :approval-file($approval.defined ?? $approval.IO !! IO::Path),
                          :approvers($approvers.defined ?? $approvers.IO !! IO::Path),
                          # a hook at a terminal shows the one wiped line while tests run; a pipe gets nothing
                          :progress($json || ($brief && !$*OUT.t) ?? Callable !! check-progress()));
            CATCH { default { $failure = $_ } }
        }
        note-unseen($root, %r) if %r && !$candidate.defined;
        with $failure {
            %r = schema => GATE-SCHEMA, outcome => 'error', mode => ($enforce ?? 'enforce' !! 'advisory'),
                 detail => .message, exit_code => 1, next => ('fix the cause above, then run iz4 gate again',).List;
            if $json { say json-encode(%r) } else { note "gate: error - {.message}"; note 'outcome: error - the check could not complete, so this is not a pass' }
            return 1;
        }
        if $json { say json-encode(%r) }
        elsif $brief && %r<outcome> eq 'pass' {
            # nothing for a person to do, so nothing is said, unless something is worth a line
            my $line = brief-line(%r);
            say $line if $line ne '';
        }
        elsif $brief && $ask && $enforce && %r<outcome> eq any(<agreement-required blocked>) && $*ERR.t && '/dev/tty'.IO.r {
            # a person is at the terminal and the hook asks them next: 'iz4 approve' shows the change once
        }
        elsif $brief {
            print hold-screen(%r, (try check-doc($root.add(ROOT-NAME)))).screen;
        }
        else {
            my $again = 'iz4 gate' ~ ($candidate.defined ?? " --candidate=$candidate" !! ' --staged') ~ ($enforce ?? ' --enforce' !! '');
            my $doc = try check-doc($root.add(ROOT-NAME));
            # on a terminal the title went first, so the outcome opens the body; in a pipe the title carries it
            # a pass is one line; --verbose, and anything a person must act on, is the whole screen
            my $sc = ($verbose ?? Screen !! gate-pass-screen(%r, :$what))
                // gate-screen(%r, :$again, :$what, :domain(($doc andthen .domain) // ''), :order(($doc andthen .invariants.map(*.id).grep(*.defined)) // ()));
            print $sc.screen(:title(!$titled));
        }
        %r<exit_code>;
    }
}
