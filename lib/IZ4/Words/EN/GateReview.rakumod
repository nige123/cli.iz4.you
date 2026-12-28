# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::GateReview;

# What iz4 says under the key 'gate-review.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    # Said by lib/IZ4/Gate/Review.rakumod.
    'gate-review.which-diff.staged-changes' =>
        'staged changes',

    # Said by lib/IZ4/Gate/Review.rakumod.
    'gate-review.which-diff.working-tree-against-head' =>
        'working tree against HEAD',

    # Said by lib/IZ4/Gate/Review.rakumod.
    'gate-review.review-prompt.this-change' =>
        'this change',

    # Said by lib/IZ4/Gate/Review.rakumod.
    'gate-review.review-prompt.you-are-reviewing-a' =>
        'You are reviewing a change to a system that keeps an IZ4 file.  IZ4' ~ "\n" ~ 'means Is For: it says what the system is for, who it is for, and the' ~ "\n" ~ 'few invariants that must remain true to keep serving them.' ~ "\n" ~ "\n" ~ 'Do two things, and nothing else.' ~ "\n" ~ "\n" ~ '1. For each invariant the change could affect, assess it.  Use exactly' ~ "\n" ~ '   one of these words, and mean it:' ~ "\n" ~ '     mechanically-verified  a test or check in the change proves it' ~ "\n" ~ '     supported-by-evidence  the diff shows it is kept, and you can point at it' ~ "\n" ~ '     apparently-consistent  nothing in the diff works against it' ~ "\n" ~ '     uncertain              the diff does not show enough to say' ~ "\n" ~ '     conflicting            the diff works against it, and you can point at it' ~ "\n" ~ '   Cite the lines or files you relied on.  Say \'uncertain\' rather than' ~ "\n" ~ '   guess.  Do not list invariants the change plainly does not touch.' ~ "\n" ~ "\n" ~ '2. Only if the change reveals enduring intent that the IZ4 does not yet' ~ "\n" ~ '   state, propose it.  The golden test: if the whole system were' ~ "\n" ~ '   rewritten tomorrow, would we regret not telling the people rebuilding' ~ "\n" ~ '   it this?  A new behaviour, a passing test, a refactor or a setting is' ~ "\n" ~ '   not a promise.  Propose at most 2, classed STRONG or POSSIBLE.' ~ "\n" ~ '   For each give a concise, accurate, understandable statement of what' ~ "\n" ~ '   must ALWAYS remain true, one sentence saying whose what it PROTECTS' ~ "\n" ~ '   (what a person would lose if it stopped holding), and the evidence' ~ "\n" ~ '   that would show it holds (a test, a check, a review).' ~ "\n" ~ '   None is a fine answer.  Never invent intent: where it depends on' ~ "\n" ~ '   the owner, class it POSSIBLE and say the question.' ~ "\n" ~ "\n" ~ 'Reply with one item per line and nothing else, in exactly this form:' ~ "\n" ~ 'INVARIANT its-name | assessment | evidence, citing lines or files' ~ "\n" ~ '(its-name is the invariant\'s full name exactly as the IZ4 gives it after PROMISE or FOUNDATION)' ~ "\n" ~ 'CANDIDATE | STRONG or POSSIBLE | what must remain true | PROTECTS: whose what it protects | EVIDENCE: what would show it holds' ~ "\n" ~ "\n" ~ 'The IZ4, effective invariants:' ~ "\n",

    # Said by lib/IZ4/Gate/Review.rakumod.
    'gate-review.review-prompt.the-change' =>
        "\n" ~ "\n" ~ '=== the change ({what}) ===' ~ "\n",

    # Said by lib/IZ4/Gate/Review.rakumod.
    'gate-review.review-prompt.end-of-change' =>
        "\n" ~ '=== end of change ===' ~ "\n",

    # Said by lib/IZ4/Gate/Review.rakumod.
    'gate-review.assessment-lines.the-agent-s-assessment' =>
        'The agent\'s assessment (an opinion with evidence, not a proof):',

;

sub gate-review-in-english(--> Hash) is export { %in-english }
