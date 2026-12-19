# iz4 agent: what an agent is told, the entry points that tell it, and how
# strongly a harness here is held to the IZ4.
unit module IZ4::Command::Agents;

use IZ4::Settings;
use IZ4;
use IZ4::Register;
use IZ4::Agents::Packet;
use IZ4::CLI::Help;
use IZ4::Agents::Launcher;
use IZ4::Agents::Integrations;
use IZ4::Agents::LegacyHook;
use IZ4::CLI::Talk;
use IZ4::Command::Agents::Wiring;

sub agent-command(Bool :$json = False, Str :$file) is export {
    my %packet = agent-packet(resolve-target($file));
    print $json ?? json-encode(%packet) ~ "\n" !! packet-text(%packet);
    0;
}

sub agent-status-command(Bool :$json = False, Bool :$strict = False, Str :$file) is export {
    my IO::Path $path = (try resolve-target($file)) // IO::Path;   # no IZ4 here is a status, not an error
    my $root   = $path.defined ?? $path.parent !! $*CWD;
    my $wiring = Wiring.here($path, $root);
    if $json { say json-encode($wiring.status) }
    else     { $wiring.say-it }
    ($strict && $wiring.needs-attention) ?? 1 !! 0;
}

#| The harness-neutral hook contract: JSON in, text for the model out,
#| exit 2 with a reason on standard error to refuse.
sub hook-command(Str $event, Str :$file) is export {
    my %input = read-input($*IN.slurp);
    my $path = try resolve-target($file);
    without $path { exit ALLOW }                # no IZ4 here: nothing to insist on
    my ($exit, $out, $err) = do given $event {
        when 'session-start' { on-session-start($path, %input) }
        when 'pre-edit'      { on-pre-edit($path, %input) }
        when 'stop'          { on-stop($path, %input) }
    };
    print $out if $out;
    note $err.trim-trailing if $err;
    exit $exit;
}

# ------------------------------------------------------------ iz4 agent install

#| The entry points are iz4's to write.  Hooks are wired by an environment
#| driver: something that knows the agent harness.  iz4 knows none, and
#| writes into none.  By default, where the driver finds a harness here
#| with nothing wired, it is asked for the advisory set, which delivers the
#| context and refuses nothing.  Wiring already there is never replaced or
#| downgraded by a default run; --hooks asks outright, --strict asks for
#| everything the harness can enforce, --/hooks leaves it alone.
sub agent-install-command(Bool :$claude = False, Bool :$skill = False, Bool :$hooks,
                          Bool :$strict = False, Str :$file) is export {
    my $root = resolve-target($file).parent;
    head('agent install', 'tell agents here about the IZ4');
    write-the-entry-points($root, :$claude, :$skill);
    fetch-a-driver-if-missing() if ($hooks // False) || $strict;

    my $driver     = driver-binary();
    my $unwired    = a-harness-waits-unwired($driver, $root);
    my $by-default = !$hooks.defined && !$strict && $unwired;
    my $wire-hooks = $hooks // ($strict || $by-default);
    say "hooks: installing the advisory set by default, since an agent harness is in use here (--/hooks to skip, --strict to add the gates)"
        if $by-default;

    say-whose-job-hooks-are($root) if !$wire-hooks && !$hooks.defined && !$driver.defined;
    my $wired = $wire-hooks ?? wire-the-hooks($driver, $root, :$strict) !! True;
    say '';
    say "These integrations only encourage adherence in tools that load them"
      ~ ($wire-hooks && $driver.defined ?? '; a hook can prove the packet was delivered and a report written, never that an invariant was honoured.' !! '.');
    $wired ?? 0 !! 1;
}

sub write-the-entry-points(IO::Path $root, Bool :$claude, Bool :$skill) {
    say-where-it-landed($_, install-agent-section($root.add($_), :$root)) for 'AGENTS.md', |($claude ?? 'CLAUDE.md' !! Empty);
    say-where-it-landed(SKILL-PATH, install-skill(:$root)) if $skill;
}

sub say-where-it-landed(Str $what, Str $state) {
    say pretty("  {$state eq 'unchanged' ?? UNCHANGED-MARK !! DONE-MARK} $what: $state");
}

#| Asked for hooks outright, iz4 first makes sure its environment driver
#| is there, installing the official 321 when it is not.
sub fetch-a-driver-if-missing() {
    return if driver-binary().defined;
    my %fetched = ensure-driver();
    given %fetched<state> {
        when 'installed' { say "321 {%fetched<version>} installed at {%fetched<path>}: the environment driver iz4 uses to wire a harness." }
        when 'updated'   { say "321 updated from {%fetched<from>} to {%fetched<version>} at {%fetched<path>}." }
        when 'failed' | 'too-old' | 'foreign' { note "321: {%fetched<note>}" }
    }
}

#| Whether the driver finds a harness in use here with nothing wired.
sub a-harness-waits-unwired($driver, IO::Path $root --> Bool) {
    return False without $driver;
    my %wiring = (try driver($driver, 'status', :$root)) // %();
    my $a-harness-is-here = so @(%wiring<harnesses> // []).grep({ .<detected> });
    $a-harness-is-here && driver-level(%wiring) eq 'none';
}

#| A plain install with no driver wires nothing; where the repository is
#| set up for an agent, one line says whose job that is.
sub say-whose-job-hooks-are(IO::Path $root) {
    my @legacy = legacy-hooks(:$root);
    return say "hooks: the Claude Code hooks an earlier iz4 wrote ({@legacy.join(', ')}) are untouched and still active; 321 {DRIVER-MIN-VERSION} or later can adopt them (321 iz4 install)"
        if @legacy;
    say "hooks: none installed. Driving an agent harness is 321's job: with 321 {DRIVER-MIN-VERSION} or later ({LAUNCHER-RELEASES}), run 321 iz4 install"
        if expected-integrations(:$root).elems > 1;
}

#| Ask the driver to wire every harness it knows.  False when it could not.
sub wire-the-hooks($driver, IO::Path $root, Bool :$strict --> Bool) {
    # Nothing here knows a harness.  Asked with --strict that is a failure;
    # asked without, it is a warning and the rest stands.
    without $driver {
        note no-driver-lines(:$root).join("\n");
        return !$strict;
    }
    my %wired = driver($driver, 'install', :$root, :advisory(!$strict));
    say "hooks via 321 {launcher-version($driver)}, for every harness it knows:";
    say "  $_" for driver-lines(%wired);
    not @(%wired<harnesses> // []).grep({ (.<action> // '') eq 'failed' });
}

#| What is said when hooks are asked for and nothing here knows a harness.
sub no-driver-lines(IO::Path :$root! --> List) {
    my $launcher = launcher-binary();
    my @legacy   = legacy-hooks(:$root);
    my @lines = "hooks: not installed.",
            "  IZ4 defines the invariant checks but does not install agent-environment hooks directly.",
            ($launcher.defined
                ?? "  No environment driver is available: the 321 here is {launcher-version($launcher)}, and wiring a harness needs {DRIVER-MIN-VERSION} or later."
                !! "  No environment driver is available."),
            "  Install 321 {DRIVER-MIN-VERSION} or later ({LAUNCHER-RELEASES}), then run: 321 iz4 install",
            "  Any other environment can call iz4 itself: iz4 context, iz4 check action, iz4 check change, iz4 verify (docs/drivers.md).";
    @lines.push("  The Claude Code hooks an earlier iz4 wrote here ({@legacy.join(', ')}) are untouched and still active.") if @legacy;
    @lines.List;
}
