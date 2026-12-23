# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 review' says, in its own words.  The sentences live here, apart
# from the logic that chooses them: lib/IZ4/Command/Review.rakumod reads the
# change and decides which one is said.  What an agent sends back is said
# as it came, so these take any value.  A sentence with something in it is
# a sub named for the moment it is said; a sentence that never changes is a
# constant.
unit module IZ4::Command::Review::Words;

constant FIX-THE-ERRORS-FIRST is export = "fix the errors 'iz4 check' reports before reviewing";

sub agent-is-reviewing($agent, $what --> Str) is export { "your agent ($agent) is reviewing $what" }

sub the-verdict(Bool :$conflicts --> Str) is export {
    $conflicts
        ?? "A conflict is the agent's reading of the diff, with its evidence above; you decide."
        !! "No conflict reported. That is one reading of the diff, not a proof.";
}

sub push-hook-installed($state --> Str) is export {
    "pre-push hook: $state (advisory; set IZ4_REVIEW_STRICT=1 to make it block on a conflict)";
}

sub no-agent-review($why --> Str) is export {
    "  · No agent review: $why (IZ4_AGENT_CMD names your agent; --offline skips this).";
}

constant NOTHING-WAITS  is export = 'nothing waits on you';
constant THE-TOUCHES-ARE-YOURS is export = 'the touches above are for you to look at';

sub candidate-invariant($class, $text --> Str)  is export { "Candidate invariant ($class): $text" }
sub it-would-protect($because --> Str)          is export { "  PROTECTS $because" }
sub evidence-that-would-show($evidence --> Str) is export { "  Evidence that would show it holds: $evidence" }

constant CONSIDER-THE-CANDIDATE       is export = 'Consider it?';
constant NOTHING-WAS-ADDED is export = "Nothing was added. Add one with 'iz4 add' if you agree.";
