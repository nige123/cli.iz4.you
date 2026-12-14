# iz4 agent: what an agent is told, the entry points that tell it, and how
# strongly a harness here is held to the IZ4.
unit module IZ4::Command::Agents;

use IZ4;
use IZ4::Register;
use IZ4::Agent;
use IZ4::Help;
use IZ4::Launcher;
use IZ4::Integrations;
use IZ4::LegacyHook;
use IZ4::CLI::Talk;

sub agent-command(Bool :$json = False, Str :$file) is export {
    my %p = agent-packet(resolve-target($file));
    print $json ?? json-encode(%p) ~ "\n" !! packet-text(%p);
    0;
}

sub agent-install-command(Bool :$claude = False, Bool :$skill = False, Bool :$hooks,
                          Bool :$strict = False, Str :$file) is export {
    my $root = resolve-target($file).parent;
    head('agent install', 'tell agents here about the IZ4');
    my sub landed(Str $what, Str $state) { say pretty("  {$state eq 'unchanged' ?? '·' !! '✓'} $what: $state") }
    landed($_, install-agent-section($root.add($_), :$root)) for 'AGENTS.md', |($claude ?? 'CLAUDE.md' !! Empty);
    landed(SKILL-PATH, install-skill(:$root)) if $skill;
    # Hooks are wired by an environment driver: something that knows
    # the agent harness.  iz4 knows none, and writes into none.  By
    # default, where the driver finds a harness here with nothing wired,
    # it is asked for the advisory set, which delivers the context and
    # refuses nothing.  Wiring already there is never replaced or
    # downgraded by a default run; --hooks asks outright, --strict asks
    # for everything the harness can enforce, --/hooks leaves it alone.
    # Asked for hooks outright, iz4 first makes sure its environment
    # driver is there, installing the official 321 when it is not.
    if (($hooks // False) || $strict) && !driver-binary().defined {
        my %d = ensure-driver();
        given %d<state> {
            when 'installed' { say "321 {%d<version>} installed at {%d<path>}: the environment driver iz4 uses to wire a harness." }
            when 'updated'   { say "321 updated from {%d<from>} to {%d<version>} at {%d<path>}." }
            when 'failed' | 'too-old' | 'foreign' { note "321: {%d<note>}" }
        }
    }
    my $driver = driver-binary();
    my %before = $driver.defined ?? ((try driver($driver, 'status', :$root)) // %()) !! %();
    my $here   = so @(%before<harnesses> // []).grep({ .<detected> });
    my $by-default = !$hooks.defined && !$strict && $here && driver-level(%before) eq 'none';
    my $hooks-now = $hooks // ($strict || $by-default);
    say "hooks: installing the advisory set by default, since an agent harness is in use here (--/hooks to skip, --strict to add the gates)"
        if $by-default;
    my $failed = False;
    # A plain install with no driver wires nothing; where the repository
    # is set up for an agent, one line says whose job that is.
    if !$hooks-now && !$hooks.defined && !$driver.defined {
        my @legacy = legacy-hooks(:$root);
        if @legacy { say "hooks: the Claude Code hooks an earlier iz4 wrote ({@legacy.join(', ')}) are untouched and still active; 321 {DRIVER-MIN-VERSION} or later can adopt them (321 iz4 install)" }
        elsif expected-integrations(:$root).elems > 1 { say "hooks: none installed. Driving an agent harness is 321's job: with 321 {DRIVER-MIN-VERSION} or later ({LAUNCHER-RELEASES}), run 321 iz4 install" }
    }
    if $hooks-now {
        with $driver -> $bin {
            my %h = driver($bin, 'install', :$root, :advisory(!$strict));
            say "hooks via 321 {launcher-version($bin)}, for every harness it knows:";
            say "  $_" for driver-lines(%h);
            $failed = so @(%h<harnesses> // []).grep({ (.<action> // '') eq 'failed' });
        }
        else {
            # Nothing here knows a harness.  Asked with --strict that is a
            # failure; asked without, it is a warning and the rest stands.
            $failed = $strict;
            note no-driver-lines(:$root).join("\n");
        }
    }
    say '';
    say "These integrations only encourage adherence in tools that load them"
      ~ ($hooks-now && $driver.defined ?? '; a hook can prove the packet was delivered and a report written, never that an invariant was honoured.' !! '.');
    $failed ?? 1 !! 0;
}

#| What is said when hooks are asked for and nothing here knows a harness.
sub no-driver-lines(IO::Path :$root! --> List) {
    my $bin = launcher-binary();
    my @legacy = legacy-hooks(:$root);
    my @l = "hooks: not installed.",
            "  IZ4 defines the invariant checks but does not install agent-environment hooks directly.",
            ($bin.defined
                ?? "  No environment driver is available: the 321 here is {launcher-version($bin)}, and wiring a harness needs {DRIVER-MIN-VERSION} or later."
                !! "  No environment driver is available."),
            "  Install 321 {DRIVER-MIN-VERSION} or later ({LAUNCHER-RELEASES}), then run: 321 iz4 install",
            "  Any other environment can call iz4 itself: iz4 context, iz4 check action, iz4 check change, iz4 verify (docs/drivers.md).";
    @l.push("  The Claude Code hooks an earlier iz4 wrote here ({@legacy.join(', ')}) are untouched and still active.") if @legacy;
    @l.List;
}

#| How the hooks an earlier iz4 wrote can be handed to a driver, given
#| what is installed here.
sub legacy-migration(--> Str) {
    my $bin = launcher-binary();
    return "321 {launcher-version(driver-binary())} can adopt this wiring: 321 iz4 install" if driver-binary().defined;
    return "321 {DRIVER-MIN-VERSION} or later can adopt this wiring; the 321 here is {launcher-version($bin)}. Nothing needs doing until then." if $bin.defined;
    "321 {DRIVER-MIN-VERSION} or later can adopt this wiring; no 321 is installed. Nothing needs doing until then.";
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

sub agent-status-command(Bool :$json = False, Bool :$strict = False, Str :$file) is export {
    my IO::Path $path = (try resolve-target($file)) // IO::Path;   # no IZ4 here is a status, not an error
    my $root = $path.defined ?? $path.parent !! $*CWD;
    my %s    = agent-status($path, :$root);
    my $bin = launcher-binary();
    with $bin { %s<launcher> = %( binary => $_, version => launcher-version($_) ) }
    # What is wired into a harness is the driver's to say; iz4 reads no
    # harness's configuration.
    my $driver = driver-binary();
    my %enf = $driver.defined ?? ((try driver($driver, 'status', :$root)) // %()) !! %();
    # The one thing iz4 does read is wiring an earlier iz4 wrote itself,
    # so that hooks still firing are never reported as absent.
    my @legacy = legacy-hooks(:$root);
    %s<hooks> = %enf ?? driver-level(%enf) !! @legacy ?? 'aware' !! 'unknown';
    %s<legacy_hooks> = %( harness => 'claude_code', file => LEGACY-SETTINGS, events => [ |@legacy ],
        managed_by => 'legacy iz4 wiring', enforcement => 'aware', migration => legacy-migration() ) if @legacy;
    %s<enforcement> = %enf if %enf;
    if $json { say json-encode(%s) }
    else {
        head('agent status', %s<iz4><present> ?? display-name($path) !! 'no IZ4 here');
        if %s<iz4><present> {
            say "  IZ4: {display-name($path)} - " ~ (%s<iz4><valid>
                ?? 'valid'
                !! "INVALID ({%s<iz4><errors>} errors - run 'iz4 check')");
            say "  {%s<iz4><binding>}";
        }
        else { say '  IZ4: none found in this directory or its parents' }
        say '';
        for 'AGENTS.md', 'CLAUDE.md', (SKILL-PATH) -> $i {
            my $status = %s<integrations>{$i};
            say pretty("  {$status eq 'current' ?? '✓' !! '✗'} " ~ integration-line($i, $status, :reason($status eq 'stale' ?? stale-reason($root.add($i)) !! '')));
        }
        say '';
        if %enf {
            say "321 {%s<launcher><version>}, an agent launcher, is installed: agent runs, suggest, review and test drafting go through it,";
            say "and it drives iz4 in every harness it knows and says how strongly it is enforced:";
            say "  $_" for driver-lines(%enf);
        }
        elsif $driver.defined { say "321 is installed at $driver but '321 iz4 status' failed" }
        elsif $bin.defined {
            say "321 {%s<launcher><version>} is installed, but wiring a harness needs {DRIVER-MIN-VERSION} or later"
              ~ (@legacy ?? '' !! ": iz4 finds no hooks of its own here, and wires none itself");
        }
        else {
            say "  321, an agent launcher, is not installed: "
              ~ (%*ENV<IZ4_AGENT_CMD> ?? "agent prompts go to your IZ4_AGENT_CMD ({%*ENV<IZ4_AGENT_CMD>})"
                                      !! "suggest, review and test drafting need it, or your own IZ4_AGENT_CMD")
              ~ (@legacy ?? '' !! ", and iz4 finds no hooks of its own here (iz4 leaves agent environments to a driver: docs/drivers.md)");
        }
        if @legacy { .say for legacy-hooks-lines(@legacy, :migration(legacy-migration())) }
        say '';
        say %s<note>;
        # the next steps for whatever is not in place, in the order that
        # clears the most first: a file to work on, then the hooks, which
        # are the one step that enforces anything, then the wording
        my @next;
        my $want-hooks = $driver.defined && %s<hooks> ne 'guarded' && so @(%enf<harnesses> // []).grep({ .<detected> });
        # With no driver nothing can be enforced; where the repository is
        # set up for an agent, getting one is the first step.
        my $want-driver = !$driver.defined && expected-integrations(:$root).elems > 1;
        my $driver-step = "install 321 {DRIVER-MIN-VERSION} or later (the environment driver), then: 321 iz4 install";
        @next.push('iz4 init') unless %s<iz4><present>;
        @next.push('iz4 check') if %s<iz4><present> && !%s<iz4><valid>;
        @next.push('321 iz4 install') if $want-hooks && %s<iz4><present>;
        @next.push($driver-step) if $want-driver && %s<iz4><present>;
        for expected-integrations(:$root) -> $i {          # the Claude entry points only where Claude is used
            @next.push(integration-next($i, %s<integrations>{$i})) unless %s<integrations>{$i} eq 'current';
        }
        @next.push('321 iz4 install') if $want-hooks && !%s<iz4><present>;
        say '';
        if @next { say-next(@next, :then('iz4 agent status')) } else { say next-line('nothing waits on you') }
    }
    my $fail = !%s<iz4><present> || !%s<iz4><valid>
            || ?%s<integrations>.values.grep(* eq 'stale' | 'malformed');
    ($strict && $fail) ?? 1 !! 0;
}
