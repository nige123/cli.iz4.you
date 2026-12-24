# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the full screen says while a change is read and signed:
# which sentence is said, and what goes in it.  The sentences themselves
# are in lib/IZ4/Words/EN/TUIChange.rakumod, each under a key that begins
# 'tui-change.', so they can be read, rewritten and translated as writing.
unit module IZ4::TUI::Change::Words;

use IZ4::Words;

#| The line over the walk: how much there is to read, and the promise
#| that nothing is signed on the way.
sub alters-n(Int $n --> Str) is export {
    my $things = $n == 1 ?? phrase('tui-change.alters-n.thing') !! "$n things";
    phrase('tui-change.alters-n.this-change-alters-read', things => $things);
}

sub n-more-lines(Int $n --> Str) is export {
    $n == 1 ?? phrase('tui-change.n-more-lines.more-line-press-to') !! phrase('tui-change.n-more-lines.more-lines-press-to', n => $n);
}

# ------------------------------------------------------------ on the home screen

#| What the feedback line says while a change waits, or once it is signed.
sub the-change-waits(Bool :$later = False --> Str) is export {
    $later ?? phrase('tui-change.the-change-waits.this-change-still-waits')
           !! phrase('tui-change.the-change-waits.this-change-waits-on');
}

# ------------------------------------------------------------ the confirm

constant CONFIRM             is export = 'CONFIRM';
sub sign-your-yes-to(Int $n --> Str) is export { $n == 1 ?? phrase('tui-change.sign-your-yes-to.sign-your-yes-to') !! phrase('tui-change.sign-your-yes-to.sign-your-yes-to-2', n => $n) }

#| Who signs, in two short lines, or that nobody can yet.
sub signed-with(Str $key --> List) is export {
    (phrase('tui-change.signed-with.with-your-key-it', key => $key), phrase('tui-change.signed-with.this-exact-change-an'));
}
sub unsigned-here() is export { (phrase('tui-change.unsigned-here.no-signing-key-is'), phrase('tui-change.unsigned-here.recorded-unsigned-iz-help')) }
