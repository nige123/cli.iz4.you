# iz4 review: a change read against the invariants, by their own words and
# then by an agent, for a person to decide.
unit module IZ4::Command::Review;

use IZ4;
use IZ4::Gate::Review;
use IZ4::Agents::Assist;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Add;

sub review-command(*@range, Str :$file, Bool :$staged = False, Bool :$for-push = False,
                   Bool :$offline = False, Bool :$strict = False, Bool :$install-hook = False, Bool :$force = False) is export {
    my $path = resolve-target($file);
    return install-the-push-hook($path, :$force) if $install-hook;

    my $doc = check-doc($path);
    user-error("fix the errors 'iz4 check' reports before reviewing") if $doc.errors;
    my ($diff, $what) = change-diff($path, |($for-push ?? (push-range($path),) !! @range), :$staged);
    head('review', $what);
    say "  $_" for offline-report($doc, $diff, :$what);
    return 0 unless $diff.trim;
    return 0 if $offline;

    my $review = try while-waiting("your agent ({agent-short()}) is reviewing $what", { agent-review($path, :$diff, :$what) });
    return say-no-agent-reviewed-it($!.message.lines.head) without $review;
    say '';
    .say for assessment-lines($review, $doc);
    consider-the-candidates($path, $review<candidates>.list) if $review<candidates>;

    my $conflicts = $review<assessments>.grep(*<level> eq 'conflicting').elems;
    say '';
    say $conflicts
        ?? "A conflict is the agent's reading of the diff, with its evidence above; you decide."
        !! "No conflict reported. That is one reading of the diff, not a proof.";
    $strict && $conflicts ?? 1 !! 0;
}

sub install-the-push-hook(IO::Path $path, Bool :$force --> Int) {
    say "pre-push hook: {install-hook($path, :$force)} (advisory; set IZ4_REVIEW_STRICT=1 to make it block on a conflict)";
    0;
}

#| The words of the invariants were still read against the change; say why
#| no agent read it too, and that nothing waits.
sub say-no-agent-reviewed-it(Str $why --> Int) {
    say '';
    say "  · No agent review: $why (IZ4_AGENT_CMD names your agent; --offline skips this).";
    say '';
    say next-line('nothing waits on you', 'the touches above are for you to look at');
    0;
}

#| What the agent thinks may be an invariant nobody has written down yet.
#| Each is shown; on a terminal the person is asked, and coached if they
#| want it.  Nothing is added without them.
sub consider-the-candidates(IO::Path $path, @candidates) {
    for @candidates -> %candidate {
        say '';
        say "Candidate invariant ({%candidate<class>.lc}): {%candidate<text>}";
        say "  PROTECTS {%candidate<because>}" if %candidate<because>;
        say "  Evidence that would show it holds: {%candidate<evidence>}" if %candidate<evidence>;
        next unless interactive();

        my $answer = yes-no-or-quit('Consider it?');
        last if $answer eq 'quit';
        next if $answer eq 'no';
        coach-into($path, :candidate(%candidate<text>), :suggested-because(%candidate<because>));
    }
    say "Nothing was added. Add one with 'iz4 add' if you agree." unless interactive();
}
