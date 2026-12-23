# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the full screen says, apart from the logic that chooses it.  Short
# sentences, one thing at a time, and the person's choices in their own
# words.  It never says more than the last run of the tests established.
unit module IZ4::TUI::Words;

# ------------------------------------------------------------ the welcome

constant STRAPLINE is export = 'what your software is for, who it is for, and what must stay true.';
constant ANY-KEY   is export = 'any key';
constant FIRST-PROMISE-AWAY is export = 'Your first promise is one question away.';

#| The foundation's five, in the order every IZ4 holds them, as the
#| welcome names them beside their place in the mark.
constant FOUNDATION-WORDS is export = ('humans first', 'do no harm', 'human agency', 'honesty', 'binding');

sub welcome-to($domain, $person --> Str) is export {
    $person ?? "$domain · welcome, $person" !! $domain;
}

#| What the welcome says of the person's own promises: only what the last
#| run of their tests showed.  The welcome runs nothing.
sub as-last-checked(Int $held, Int $others --> Str) is export {
    my @said;
    @said.push("$held held when last checked") if $held;
    @said.push("$others not shown held yet") if $others;
    @said.join(' · ');
}

# ------------------------------------------------------------ the home screen

constant FOUNDATION-WORD-FOR-WORD    is export = 'held word for word';
constant FOUNDATION-ALTERED is export = 'not word for word: iz4 foundation restore puts it back';
constant NOTHING-WAITS-NOW      is export = 'nothing waits on you';
constant NONE-OF-ITS-OWN-YET    is export = 'no promises of its own yet';
constant NO-TEST-YET        is export = 'no test yet';

sub n-broken(Int $n --> Str)    is export { $n == 1 ?? '1 promise broken' !! "$n promises broken" }
sub n-unchecked(Int $n --> Str) is export { $n == 1 ?? '1 not checked yet' !! "$n not checked yet" }

sub when-words(Str $when --> Str) is export { "when $when" }

constant ITS-STAGE is export = %(
    established => 'established',
    exploring   => 'exploring',
);

#| The line under the card that says where the promise stands, and the
#| one thing to do about it.
sub standing-of(Str $name, Str $mark, Str $test --> Str) is export {
    given $mark {
        when 'held'    { "◆ $name held when its test last ran." }
        when 'broken'  { "✕ $name is broken: its test failed. Next: make it pass, then press 0." }
        when 'unknown' { "? $name could not be checked: its test did not run to the end." }
        default        { $test ?? "◇ $name has a test that has not run yet. Press 0 to run it."
                                !! "◇ $name has no test yet, so nothing shows it held." }
    }
}

# ------------------------------------------------------------ what happened

sub it-held(Str $name, Str $test --> Str)        is export { "✓ $name held: $test passed just now." }
sub it-broke(Str $name, Str $test --> Str)        is export { "✕ $name is broken: $test failed just now." }
sub not-assessed(Str $name, Str $detail --> Str)  is export { "? $name could not be checked: $detail" }
sub running-its-test(Str $test --> Str)           is export { $test eq '*' ?? 'running every test' !! "running $test" }
#| Every promise held: just now, after a run, or as the last run left them.
sub all-held(Int $n, Bool :$just-now = False --> Str) is export {
    my $when = $just-now ?? ($n == 1 ?? 'by its test just now' !! 'by their tests just now')
                         !! ($n == 1 ?? 'when its test last ran' !! 'when their tests last ran');
    $n == 1 ?? "◆ Held $when, and the foundation word for word." !! "◆ All $n held $when, and the foundation word for word.";
}
sub back-from(Str $what --> Str) is export { "Back from $what. iz4 has read the IZ4 again." }

constant NO-TEST-TO-RUN  is export = 'No test names this promise yet. Choose "Give it a test".';
constant NOT-A-WORD      is export = 'That is not one of the words here. Press ? to see them.';
constant PRESS-TO-RETURN is export = 'Press enter to go back to iz4.';
constant TOO-SMALL       is export = 'iz4 needs a window of at least 80 by 24.';
constant NOT-HERE        is export =
    'The full screen needs a terminal on Linux or macOS. Every command still works here: iz4 help.';
constant THERE-IS-NO-IZ4-YET     is export = 'There is no IZ4 here yet. Start one with: iz4 init';

# ------------------------------------------------------------ the keys

constant KEYS-HOME   is export = '[↑↓] a promise   [0-4] choose   [enter] do   / a word   ? keys';
constant KEYS-CHOOSE is export = '[0-4] choose   [enter] do   [esc] leave';
constant KEYS-WORD   is export = 'type a word   [enter] do   [esc] back';
constant KEYS-HELP   is export = '[esc] back';

#| The keys, said once in full, for ?.
constant KEYS-EXPLAINED is export = (
    '↑ ↓        move the lens to another promise',
    '0 to 4     choose; 0 is always the main thing to do',
    'enter      do what is chosen',
    '/          type a choice\'s word instead: /test, /log',
    'esc        go back; on the home screen, leave iz4',
    '?          these keys',
);

# ------------------------------------------------------------ the demo

constant DEMO-NOTICE is export = 'a demo: nothing here is yours';
constant DEMO-INVITE is export = '◈ This is iz4 at work on a made-up bakery. Watch, or press enter.';
constant DEMO-DONE   is export = '◈ That is the demo. iz4 held the promise until a person said otherwise.';
