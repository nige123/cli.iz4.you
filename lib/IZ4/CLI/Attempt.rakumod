# Running a command: its mistakes become one line and an exit code, and a
# command that changed intent is followed by making sure enforcement is on.
unit module IZ4::CLI::Attempt;

use IZ4;
use IZ4::Launcher;
use IZ4::CLI::Talk;

# Run a command body; user errors become one-line messages and exit 1.
constant INACTIVE-NOTE = 'The IZ4 intent is recorded, but harness enforcement is currently inactive.';

sub attempt(&body, Bool :$intent = False) is export {
    # A command that changes intent is followed, when it succeeded and
    # really changed something, by making sure enforcement is in place.
    my $*IZ4-INTENT-CHANGED = False;
    my $before = $intent ?? intent-digest() !! '';
    my $rc = body() // 0;
    if $intent && $rc == 0 && ($*IZ4-INTENT-CHANGED || intent-digest() ne $before) {
        try { activate-enforcement(); CATCH { default { note "enforcement: {.message.lines.head}"; note INACTIVE-NOTE } } }
    }
    exit $rc;
    CATCH {
        when X::IZ4 {
            my $message = .message.trim-trailing;
            # a command that writes the IZ4 says what became of it, as far as the file shows
            if $intent {
                my $after = intent-digest();
                my $creating = (@*ARGS[0] // '') eq 'init';
                $message ~= $before eq '' && $after eq '' ?? ($creating ?? "\nNo IZ4 was written." !! '')
                          !! $after eq $before ?? "\nThe IZ4 is unchanged."
                          !! "\nThe IZ4 changed before this stopped: 'git diff IZ4' shows how.";
            }
            note brief-mode() ?? $message.lines.join(' ') !! $message;
            exit 1;
        }
        # A closed pipe (iz4 ... | head) is normal, never a stack trace.
        when *.message.contains('Broken pipe') { try $*OUT.close; exit 0 }
    }
}

#| The nearest IZ4's content identity, or '' when there is none: how a
#| command that may or may not have changed the file is told apart.
sub intent-digest(--> Str) {
    my $path = try resolve-target(Str);
    return '' without $path;
    $path.f ?? (try sha256-file($path)) // '' !! '';
}

#| After a successful change of intent: make sure the environment driver
#| is there (installing the official 321 when it is not), ask it to
#| activate enforcement, and report what is really in place.  Nothing
#| here can undo the change that was just made, and nothing is called
#| active until 321 has wired it and read it back.
sub activate-enforcement() {
    return if enforcement-disabled();
    my $path = try resolve-target(Str);
    return without $path;
    my $root = $path.parent;
    my %r = ensure-enforcement(:$root);
    my %d = %r<driver>;
    given %d<state> {
        when 'installed' { say "321 {%d<version>} installed at {%d<path>}: the environment driver iz4 uses to activate enforcement." }
        when 'updated'   { say "321 updated from {%d<from>} to {%d<version>} at {%d<path>}." }
    }
    if %d<state> eq any(<failed too-old foreign>) {
        my $why = %d<state> eq 'failed'  ?? "321 could not be installed ({%d<note>})"
               !! %d<state> eq 'too-old' ?? "{%d<note>}"
               !!                           "321 was left alone ({%d<note>})";
        quiet("$why, so agent enforcement could not be activated.");
        quiet(INACTIVE-NOTE);
        return;
    }
    with %r<error> {
        quiet("321 {%d<version>} could not activate enforcement ($_).");
        quiet(INACTIVE-NOTE);
        return;
    }
    if !%r<detected> {
        say "enforcement: 321 {%d<version>} found no agent harness here, so there is nothing to wire.";
        return;
    }
    # wiring that was already in place and stayed so is nothing to tell a person
    my @h = @(%r<report><harnesses> // []).grep(*.<detected>);
    return if %d<state> eq 'ready' && %r<active> && @h
           && !@h.grep({ (.<action> // '') ne 'unchanged' || (.<error> // '') ne '' });
    say '';
    say "enforcement, as 321 {%d<version>} wired it and read it back:";
    say "  $_" for driver-lines(%r<report>);
    note INACTIVE-NOTE if !%r<active>;
}
