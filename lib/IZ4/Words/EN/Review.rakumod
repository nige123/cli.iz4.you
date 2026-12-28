# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Review;

# What iz4 says under the key 'review.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'review.fix-the-errors-first' =>
        'fix the errors \'iz4 check\' reports before reviewing',

    'review.agent-is-reviewing' =>
        'your agent ({agent}) is reviewing {what}',

    'review.push-hook-installed' =>
        'pre-push hook: {state} (advisory; set IZ4_REVIEW_STRICT=1 to make it block on a conflict)',

    'review.no-agent-review' =>
        '  · No agent review: {why} (IZ4_AGENT_CMD names your agent; --offline skips this).',

    'review.nothing-waits' =>
        'nothing waits on you',

    'review.the-touches-are-yours' =>
        'the touches above are for you to look at',

    'review.candidate-invariant' =>
        'Candidate invariant ({class}): {text}',

    'review.it-would-protect' =>
        '  PROTECTS {protects}',

    'review.evidence-that-would-show' =>
        '  Evidence that would show it holds: {evidence}',

    'review.consider-the-candidate' =>
        'Consider it?',

    'review.nothing-was-added' =>
        'Nothing was added. Add one with \'iz4 add\' if you agree.',

    'review.the-verdict.a-conflict-is-the' =>
        'A conflict is the agent\'s reading of the diff, with its evidence above; you decide.',

    # Within the-verdict.
    'review.the-verdict.no-conflict-reported-that' =>
        'No conflict reported. That is one reading of the diff, not a proof.',

;

sub review-in-english(--> Hash) is export { %in-english }
