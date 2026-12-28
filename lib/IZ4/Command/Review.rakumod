# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 review: a change read against the invariants, by their own words and
# then by an agent, for a person to decide.
unit module IZ4::Command::Review;

use IZ4;
use IZ4::Gate::Review;
use IZ4::Agents::Assist;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Add;
use IZ4::Command::Review::Words;
use IZ4::Words;

sub review-command(*@range, Str :$file, Bool :$staged = False, Bool :$for-push = False,
                   Bool :$offline = False, Bool :$strict = False, Bool :$install-hook = False, Bool :$force = False) is export {
    my $path = resolve-target($file);
    return install-the-push-hook($path, :$force) if $install-hook;

    my $doc = check-doc($path);
    user-error(phrase('review.fix-the-errors-first')) if $doc.errors;
    my ($diff, $what) = change-diff($path, |($for-push ?? (push-range($path),) !! @range), :$staged);
    head('review', $what);
    say "  $_" for offline-report($doc, $diff, :$what);
    return 0 unless $diff.trim;
    return 0 if $offline;

    my $review = try while-waiting(phrase('review.agent-is-reviewing', agent => agent-short(), what => $what), { agent-review($path, :$diff, :$what) });
    return say-no-agent-reviewed-it($!.message.lines.head) without $review;
    say '';
    .say for assessment-lines($review, $doc);
    consider-the-candidates($path, $review<candidates>.list) if $review<candidates>;

    my $conflicts = $review<assessments>.grep(*<level> eq 'conflicting').elems;
    say '';
    say the-verdict(:conflicts(so $conflicts));
    $strict && $conflicts ?? 1 !! 0;
}

sub install-the-push-hook(IO::Path $path, Bool :$force --> Int) {
    say phrase('review.push-hook-installed', state => install-hook($path, :$force));
    0;
}

#| The words of the invariants were still read against the change; say why
#| no agent read it too, and that nothing waits.
sub say-no-agent-reviewed-it(Str $why --> Int) {
    say '';
    say phrase('review.no-agent-review', why => $why);
    say '';
    say next-line(phrase('review.nothing-waits'), phrase('review.the-touches-are-yours'));
    0;
}

#| What the agent thinks may be an invariant nobody has written down yet.
#| Each is shown; on a terminal the person is asked, and coached if they
#| want it.  Nothing is added without them.
sub consider-the-candidates(IO::Path $path, @candidates) {
    for @candidates -> %candidate {
        say '';
        say phrase('review.candidate-invariant', class => %candidate<class>.lc, text => %candidate<text>);
        say phrase('review.it-would-protect', protects => %candidate<protects>) if %candidate<protects>;
        say phrase('review.evidence-that-would-show', evidence => %candidate<evidence>) if %candidate<evidence>;
        next unless interactive();

        my $answer = yes-no-or-quit(phrase('review.consider-the-candidate'));
        last if $answer eq 'quit';
        next if $answer eq 'no';
        coach-into($path, :candidate(%candidate<text>), :suggested-protects(%candidate<protects>));
    }
    say phrase('review.nothing-was-added') unless interactive();
}
