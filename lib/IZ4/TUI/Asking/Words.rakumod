# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the full screen says around a new promise.  The questions are the
# coach's own, word for word, as iz4 add asks them; these are the words
# around them.
unit module IZ4::TUI::Asking::Words;

constant A-NEW-PROMISE   is export = 'a new promise';
constant THINKING        is export = '...';
constant KEYS-ASKING     is export = '[enter] answer   [esc] leave it out   the words are yours: iz4 only asks';

#| The stages of a promise, in the order the card holds them, as the
#| screen's top rows name them.
constant STAGES is export = (
    ('when',     'WHEN',     'when it applies'),
    ('always',   'ALWAYS',   'what must stay true there'),
    ('protects', 'PROTECTS', 'whose what it keeps'),
);

constant NAME-IT-QUESTION is export = 'Name it: a few lower-case words joined by hyphens, like refund-paid.';
constant NAME-IT-WHY      is export = 'The name is how people, tests and tools refer to it, and it never changes.';

sub stage-of-n(Int $k, Int $n --> Str) is export { "$k of $n" }

#| What the home screen says once the asking is over.
sub promise-added(Str $name --> Str) is export {
    "✓ $name is added, exploring. Press 0 to give it a test.";
}
constant NOTHING-ADDED-HERE is export = 'Nothing was added. Your IZ4 is as it was.';
sub not-for-the-iz4(Str $where --> Str) is export { "◇ Nothing was added: it belongs in $where, not the IZ4." }
sub left-for-you(Str $why --> Str) is export { "◇ Nothing was added: $why" }
sub the-asking-stopped(Str $why --> Str) is export { "? The asking stopped: $why. Nothing was added." }
