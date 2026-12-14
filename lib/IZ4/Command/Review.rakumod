# iz4 review: a change read against the invariants, by their own words and
# then by an agent, for a person to decide.
unit module IZ4::Command::Review;

use IZ4;
use IZ4::Review;
use IZ4::Assist;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Add;

sub review-command(*@range, Str :$file, Bool :$staged = False, Bool :$for-push = False,
                   Bool :$offline = False, Bool :$strict = False, Bool :$install-hook = False, Bool :$force = False) is export {
    my $path = resolve-target($file);
    if $install-hook {
        say "pre-push hook: {install-hook($path, :$force)} (advisory; set IZ4_REVIEW_STRICT=1 to make it block on a conflict)";
        return 0;
    }
    my $doc = check-doc($path);
    user-error("fix the errors 'iz4 check' reports before reviewing") if $doc.errors;
    my ($diff, $what) = change-diff($path, |($for-push ?? (push-range($path),) !! @range), :$staged);
    head('review', $what);
    say "  $_" for offline-report($doc, $diff, :$what);
    return 0 unless $diff.trim;
    return 0 if $offline;

    my $review = try while-waiting("your agent ({agent-short()}) is reviewing $what", { agent-review($path, :$diff, :$what) });
    without $review {
        say '';
        say "  · No agent review: {$!.message.lines.head} (IZ4_AGENT_CMD names your agent; --offline skips this).";
        say '';
        say next-line('nothing waits on you', 'the touches above are for you to look at');
        return 0;
    }
    say '';
    .say for assessment-lines($review, $doc);
    my $conflicts = $review<assessments>.grep(*<level> eq 'conflicting').elems;

    if $review<candidates> {
        for $review<candidates>.list -> %c {
            say '';
            say "Candidate invariant ({%c<class>.lc}): {%c<text>}";
            say "  PROTECTS {%c<because>}" if %c<because>;
            say "  Evidence that would show it holds: {%c<evidence>}" if %c<evidence>;
            if interactive() {
                my $answer = (ask('Consider it? [Y/n/q] ') // 'q').trim.lc;
                last if $answer.starts-with('q');
                next if $answer.starts-with('n');
                coach-into($path, :candidate(%c<text>), :suggested-because(%c<because>));
            }
        }
        say "Nothing was added. Add one with 'iz4 add' if you agree." unless interactive();
    }
    say '';
    say $conflicts
        ?? "A conflict is the agent's reading of the diff, with its evidence above; you decide."
        !! "No conflict reported. That is one reading of the diff, not a proof.";
    $strict && $conflicts ?? 1 !! 0;
}
