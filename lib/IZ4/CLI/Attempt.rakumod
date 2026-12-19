# Running a command: its mistakes become one line and an exit code, and a
# command that changed intent is followed by making sure enforcement is on.
unit module IZ4::CLI::Attempt;

use IZ4;
use IZ4::Agents::Launcher;
use IZ4::CLI::Talk;

constant INACTIVE-NOTE = 'The IZ4 intent is recorded, but harness enforcement is currently inactive.';

#| Run a command's body and leave with its exit code.  A mistake a person
#| can put right is said in one line and exits 1.  A command that changes
#| intent (:intent) is followed, when it worked and really changed
#| something, by making sure enforcement is in place.
sub attempt(&body, Bool :$intent = False) is export {
    my $*IZ4-INTENT-CHANGED = False;      # a command sets this when a person agreed to a change
    my $before = $intent ?? intent-digest() !! '';

    my $rc = body() // 0;
    make-sure-of-enforcement() if $intent && $rc == 0 && intent-changed-since($before);
    exit $rc;

    CATCH {
        when X::IZ4 { note refusal(.message, :$intent, :$before); exit 1 }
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

sub intent-changed-since(Str $before --> Bool) {
    so $*IZ4-INTENT-CHANGED || intent-digest() ne $before;
}

#| What a refused command says: the reason, and for a command that writes
#| the IZ4, what became of the file.
sub refusal(Str $reason, Bool :$intent, Str :$before --> Str) {
    my $message = $reason.trim-trailing;
    $message ~= what-became-of-the-iz4($before) if $intent;
    brief-mode() ?? $message.lines.join(' ') !! $message;
}

#| As far as the file shows: whether a command that stopped part way left
#| the IZ4 as it found it.
sub what-became-of-the-iz4(Str $before --> Str) {
    my $after    = intent-digest();
    my $creating = (@*ARGS[0] // '') eq 'init';
    return $creating ?? "\nNo IZ4 was written." !! '' if $before eq '' && $after eq '';
    return "\nThe IZ4 is unchanged." if $after eq $before;
    "\nThe IZ4 changed before this stopped: 'git diff IZ4' shows how.";
}

# ------------------------------------------------------------ enforcement

#| Enforcement that cannot be activated never undoes the change of intent
#| that was just made: it is said, and the command still succeeds.
sub make-sure-of-enforcement() {
    activate-enforcement();
    CATCH { default { note "enforcement: {.message.lines.head}"; note INACTIVE-NOTE } }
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

    my %result = ensure-enforcement(:root($path.parent));
    my %driver = %result<driver>;
    say-what-became-of-the-driver(%driver);
    return say-inactive(why-no-driver(%driver)) if %driver<state> eq any(<failed too-old foreign>);
    return say-inactive("321 {%driver<version>} could not activate enforcement ($_).") with %result<error>;
    return say "enforcement: 321 {%driver<version>} found no agent harness here, so there is nothing to wire."
        unless %result<detected>;
    return if nothing-new-was-wired(%result);

    say '';
    say "enforcement, as 321 {%driver<version>} wired it and read it back:";
    say "  $_" for driver-lines(%result<report>);
    note INACTIVE-NOTE if !%result<active>;
}

sub say-what-became-of-the-driver(%driver) {
    given %driver<state> {
        when 'installed' { say "321 {%driver<version>} installed at {%driver<path>}: the environment driver iz4 uses to activate enforcement." }
        when 'updated'   { say "321 updated from {%driver<from>} to {%driver<version>} at {%driver<path>}." }
    }
}

sub why-no-driver(%driver --> Str) {
    my $why = do given %driver<state> {
        when 'failed'  { "321 could not be installed ({%driver<note>})" }
        when 'too-old' { "{%driver<note>}" }
        default        { "321 was left alone ({%driver<note>})" }
    };
    "$why, so agent enforcement could not be activated.";
}

sub say-inactive(Str $why) {
    quiet($why);
    quiet(INACTIVE-NOTE);
}

#| Wiring that was already in place and stayed so is nothing to tell a person.
sub nothing-new-was-wired(%result --> Bool) {
    my @harnesses = @(%result<report><harnesses> // []).grep(*.<detected>);
    return False unless %result<driver><state> eq 'ready' && %result<active> && @harnesses;
    !@harnesses.grep({ (.<action> // '') ne 'unchanged' || (.<error> // '') ne '' });
}
