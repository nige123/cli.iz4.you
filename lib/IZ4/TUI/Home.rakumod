# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the home screen shows, as plain data: the project's promises, the
# lens on one of them, the choice under the cursor, and the line of
# feedback.  Nothing here reads the disk, the clock or the keys, so a test
# or the demo builds a Home by hand and draws it.
unit module IZ4::TUI::Home;

#| One promise as the screen shows it.  mark is what the last run of its
#| tests showed: held, broken, unknown, or promised (nothing shows it yet).
class ShownPromise is export {
    has Str $.name     is required;   # short, under the project's domain
    has Str $.id       = $!name;      # in full
    has Str $.when     = '';
    has Str $.always   = '';
    has Str $.protects = '';
    has Str $.mark     is rw = 'promised';
    has Str $.test     = '';          # the first test that names it, from the project's root
    has Int $.line     = 1;           # its card's first line in the IZ4
    has Int $.last-line = $!line;     # ...and its last
    has Str $.detail   is rw = '';    # what its test said when it last failed
    has Bool $.exploring = False;

    method has-test(--> Bool) { $!test ne '' }
}

#| The home screen's state.
class Home is export {
    has Str  $.domain     = '';
    has Str  $.person     = '';         # the person's first name, from Git, to welcome them
    has Bool $.foundation-intact = True;
    has      @.promises;                # ShownPromise
    has Int  $.lens       is rw = 0;    # which promise the lens is on
    has Int  $.choice     is rw = 0;    # which of 0 to 4 is chosen
    has Str  $.flash      is rw = '';   # the line of feedback: what just happened
    has      $.flash-at   is rw = 0;    # when it was said, in seconds
    has Str  $.running    is rw = '';   # the test being run now, if one is
    has Str  $.mode       is rw = 'home';   # home | keys | word
    has Str  $.word       is rw = '';   # what is typed after /
    has Bool $.demo       = False;
    has Bool $.paused     is rw = False;   # the demo's story, held where it is
    has      @.feed       is rw;        # the demo's story so far, a line each
    has Str  $.invite     is rw = '';   # a line of invitation, where feedback goes
    has Str  $.change     is rw = '';   # a staged change of intent: '' none, waits (for a yes) or signed
    has Bool $.later      is rw = False;   # the person chose to look around before reading it

    method lensed() { @!promises[$!lens] // ShownPromise }

    #| Whether a staged change is what the choices are about: it waits on
    #| the person, or is signed and ready to commit, and they have not
    #| chosen to look around first.
    method change-comes-first(--> Bool) { $!change ne '' && !$!later }

    method count(Str $mark --> Int) { +@!promises.grep(*.mark eq $mark) }

    #| Whether every promise held when its test last ran.
    method all-held(--> Bool) { so @!promises && @!promises.all.mark eq 'held' }

    #| How settled the promises are, in the title.
    method stage(--> Str) {
        return 'new' unless @!promises;
        @!promises.grep(*.exploring) == @!promises ?? 'exploring' !! 'established';
    }

    #| Move the lens up or down the list; it stops at the ends.
    method move-lens(Int $by) {
        return unless @!promises;
        $!lens = (($!lens + $by) max 0) min @!promises.end;
        $!choice = 0;
    }

    #| Put the lens on the first broken promise, if one is: what needs the
    #| person comes to them.
    method lens-on-trouble() {
        my $at = @!promises.first(*.mark eq 'broken', :k);
        $!lens = $at with $at;
    }

    method say(Str $line, $at = now.Num) { $!flash = $line; $!flash-at = $at }
}
