# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the full screen says: which sentence is said, and what
# goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/TUI.rakumod, each under a key that begins 'tui.', so
# they can be read, rewritten and translated as writing.
#
# Short sentences, one thing at a time, and the person's choices in their
# own words.  It never says more than the last run of the tests
# established.
unit module IZ4::TUI::Words;

use IZ4::Words;

# ------------------------------------------------------------ the welcome

#| The foundation's five, in the order every IZ4 holds them, as the
#| welcome names them beside their place in the mark.
sub foundation-words() is export { (phrase('tui.foundation-words.humans-first'), phrase('tui.foundation-words.do-no-harm'), phrase('tui.foundation-words.human-agency'), 'honesty', 'binding') }

sub welcome-to($domain, $person --> Str) is export {
    $person ?? phrase('tui.welcome-to', domain => $domain, person => $person) !! $domain;
}

#| What the welcome says of the person's own promises: only what the last
#| run of their tests showed.  The welcome runs nothing.
sub as-last-checked(Int $held, Int $others --> Str) is export {
    my @said;
    @said.push(phrase('tui.as-last-checked.held-when-last-checked', held => $held)) if $held;
    @said.push(phrase('tui.as-last-checked.not-shown-held-yet', others => $others)) if $others;
    @said.join(' · ');
}

# ------------------------------------------------------------ the home screen

sub n-broken(Int $n --> Str)    is export { $n == 1 ?? phrase('tui.n-broken.promise-broken') !! phrase('tui.n-broken.promises-broken', n => $n) }
sub n-unchecked(Int $n --> Str) is export { $n == 1 ?? phrase('tui.n-unchecked.not-checked-yet') !! phrase('tui.n-unchecked.not-checked-yet-2', n => $n) }

constant ITS-STAGE is export = %(
    established => 'established',
    exploring   => 'exploring',
);

#| The line under the card that says where the promise stands, and the
#| one thing to do about it.
sub standing-of(Str $name, Str $mark, Str $test --> Str) is export {
    given $mark {
        when 'held'    { phrase('tui.standing-of.held-when-its-test', name => $name) }
        when 'broken'  { phrase('tui.standing-of.is-broken-its-test', name => $name) }
        when 'unknown' { phrase('tui.standing-of.could-not-be-checked', name => $name) }
        default        { $test ?? phrase('tui.standing-of.has-a-test-that', name => $name)
                                !! phrase('tui.standing-of.has-no-test-yet', name => $name) }
    }
}

# ------------------------------------------------------------ what happened

sub running-its-test(Str $test --> Str)           is export { $test eq '*' ?? phrase('tui.running-its-test') !! "running $test" }
#| Every promise held: just now, after a run, or as the last run left them.
sub all-held(Int $n, Bool :$just-now = False --> Str) is export {
    my $when = $just-now ?? ($n == 1 ?? phrase('tui.all-held.by-its-test-just') !! phrase('tui.all-held.by-their-tests-just'))
                         !! ($n == 1 ?? phrase('tui.all-held.when-its-test-last') !! phrase('tui.all-held.when-their-tests-last'));
    $n == 1 ?? phrase('tui.all-held.held-and-the-foundation', when => $when) !! phrase('tui.all-held.all-held-and-the', n => $n, when => $when);
}

# ------------------------------------------------------------ the keys

#| The keys, said once in full, for ?.
sub keys-explained() is export { (
    phrase('tui.keys-explained.move-the-lens-to'),
    phrase('tui.keys-explained.to-choose-is-always'),
    phrase('tui.keys-explained.enter-do-what-is'),
    phrase('tui.keys-explained.type-a-choice-s'),
    phrase('tui.keys-explained.esc-go-back-on'),
    phrase('tui.keys-explained.these-keys'),
) }
