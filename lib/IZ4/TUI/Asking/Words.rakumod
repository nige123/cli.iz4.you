# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the full screen says around a new promise: which sentence
# is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/TUIAsking.rakumod, each under a key that begins
# 'tui-asking.', so they can be read, rewritten and translated as writing.
unit module IZ4::TUI::Asking::Words;

use IZ4::Words;

#| The stages of a promise, in the order the card holds them, as the
#| screen's top rows name them.
sub stages() is export { (
    ('when',     'WHEN',     phrase('tui-asking.stages.when-it-applies')),
    ('always',   'ALWAYS',   phrase('tui-asking.stages.what-must-stay-true')),
    ('protects', 'PROTECTS', phrase('tui-asking.stages.whose-what-it-keeps')),
) }
