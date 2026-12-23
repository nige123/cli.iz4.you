# Copyright Nige Ltd. Author: Nigel Hamilton.
# What is said when an invariant's test fails and a person settles which is
# right, the software or the promise, in its own words.  The sentences live
# here, apart from the logic that chooses them:
# lib/IZ4/Command/Settle.rakumod asks and decides which one is said.  A
# sentence with something in it is a sub named for the moment it is said;
# a sentence that never changes is a constant.
unit module IZ4::Command::Settle::Words;

# ------------------------------------------------------------ the question

sub it-stands-for-the-foundation(%check --> Str) is export {
    "{%check<file>} fails, and it stands for the foundation ({%check<invariants>.join(', ')}): that part is the software's to put right.";
}

sub they-disagree($id --> Str) is export { "The software and the IZ4 disagree about $id." }
sub it-fails($file --> Str)    is export { "✗ $file fails" }

constant WHICH-IS-RIGHT is export = (
    'Which is right?',
    '  s  the promise: the software should keep it, and I will fix the software',
    '  i  the software: bring the promise up to date',
    '  w  neither needs it any more: withdraw the promise',
);

constant S-I-OR-W      is export = '[s/i/w] ';
constant TYPE-S-I-OR-W is export = 'Type s, i or w.';
constant NO-ANSWER     is export = 'No answer, so nothing changed.';

# ------------------------------------------------------------ the three answers

sub you-kept($id --> Str)  is export { "✓ You kept $id. The promise stands; the software has to catch up." }
sub fix-it($file --> Str)  is export { "  Fix it and commit again: $file will say when it holds." }
sub removed($file --> Str) is export { "Removed $file." }
sub withdrawn($id --> Str) is export { "✓ $id is withdrawn; its name is retired, and Git keeps its words." }

constant IT-COULD-SAY       is export = 'It could say:';
constant ENTER-KEEPS-THAT   is export = "Enter keeps that; or type the words you mean.\n> ";
constant WHAT-SHOULD-IT-SAY is export = "What should it say now?\n> ";
constant NO-WORDS           is export = 'No words, so nothing changed.';

sub now-says($id, $words --> Str) is export { "✓ $id now says: $words" }

sub asking-what-is-true($agent --> Str) is export { "Asking $agent what is true of the software now ..." }

sub take-out-the-old-test($file --> Str) is export {
    "$file checks the old words. Take it out, so a new one can be written ('iz4 test')? [Y/n] ";
}
