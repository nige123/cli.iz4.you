# What is in place here to hold an agent to the IZ4: the entry points that
# tell it, the 321 that drives a harness, and what that 321 says is wired.
# Found out once, then said as a document (--json) or a screen.
unit module IZ4::Command::Agents::Wiring;

use IZ4::Settings;
use IZ4;
use IZ4::CLI::Help;
use IZ4::Agents::Launcher;
use IZ4::Agents::Integrations;
use IZ4::Agents::LegacyHook;
use IZ4::CLI::Talk;

#| How the hooks an earlier iz4 wrote can be handed to a driver, given
#| what is installed here.
sub legacy-migration(--> Str) {
    my $launcher = launcher-binary();
    return "321 {launcher-version(driver-binary())} can adopt this wiring: 321 iz4 install" if driver-binary().defined;
    return "321 {DRIVER-MIN-VERSION} or later can adopt this wiring; the 321 here is {launcher-version($launcher)}. Nothing needs doing until then." if $launcher.defined;
    "321 {DRIVER-MIN-VERSION} or later can adopt this wiring; no 321 is installed. Nothing needs doing until then.";
}

class Wiring is export {
    has IO::Path $.path;               # the IZ4; undefined where there is none
    has IO::Path $.root is required;
    has          %.status;             # the document 'iz4 agent status --json' prints
    has          $.launcher;           # a 321 on this machine, whatever its version
    has          $.driver;             # a 321 new enough to wire a harness
    has          %.enforcement;        # what that driver says is wired
    has          @.legacy;             # hooks an earlier iz4 wrote itself

    #| What is wired into a harness is the driver's to say; iz4 reads no
    #| harness's configuration.  The one thing iz4 does read is wiring an
    #| earlier iz4 wrote itself, so that hooks still firing are never
    #| reported as absent.
    method here(IO::Path $path, IO::Path $root) {
        my %status      = agent-status($path, :$root);
        my $launcher    = launcher-binary();
        my $driver      = driver-binary();
        my %enforcement = $driver.defined ?? ((try driver($driver, 'status', :$root)) // %()) !! %();
        my @legacy      = legacy-hooks(:$root);

        with $launcher { %status<launcher> = %( binary => $_, version => launcher-version($_) ) }
        %status<hooks> = %enforcement ?? driver-level(%enforcement) !! @legacy ?? 'aware' !! 'unknown';
        %status<legacy_hooks> = %(
            harness     => 'claude_code',
            file        => LEGACY-SETTINGS,
            events      => [ |@legacy ],
            managed_by  => 'legacy iz4 wiring',
            enforcement => 'aware',
            migration   => legacy-migration(),
        ) if @legacy;
        %status<enforcement> = %enforcement if %enforcement;
        self.new(:$path, :$root, :%status, :$launcher, :$driver, :%enforcement, :@legacy);
    }

    #| Whether anything here is not as it should be: --strict fails on it.
    method needs-attention(--> Bool) {
        my %iz4 = %!status<iz4>;
        so !%iz4<present> || !%iz4<valid> || %!status<integrations>.values.grep(* eq 'stale' | 'malformed');
    }

    # ------------------------------------------------------------ the screen

    method say-it() {
        my %iz4 = %!status<iz4>;
        head('agent status', %iz4<present> ?? display-name($!path) !! 'no IZ4 here');
        self!say-the-iz4;
        say '';
        self!say-the-entry-points;
        say '';
        self!say-the-driver;
        if @!legacy { .say for legacy-hooks-lines(@!legacy, :migration(legacy-migration())) }
        say '';
        say %!status<note>;
        say '';
        my @next = self.next-steps;
        return say next-line('nothing waits on you') unless @next;
        say-next(@next, :then('iz4 agent status'));
    }

    method !say-the-iz4() {
        my %iz4 = %!status<iz4>;
        return say '  IZ4: none found in this directory or its parents' unless %iz4<present>;
        say "  IZ4: {display-name($!path)} - " ~ (%iz4<valid>
            ?? 'valid'
            !! "INVALID ({%iz4<errors>} errors - run 'iz4 check')");
        say "  {%iz4<binding>}";
    }

    method !say-the-entry-points() {
        for 'AGENTS.md', 'CLAUDE.md', (SKILL-PATH) -> $file {
            my $status = %!status<integrations>{$file};
            my $reason = $status eq 'stale' ?? stale-reason($!root.add($file)) !! '';
            say pretty("  {$status eq 'current' ?? DONE-MARK !! FAILED-MARK} " ~ integration-line($file, $status, :$reason));
        }
    }

    #| The 321 here, and what it says it has wired.
    method !say-the-driver() {
        my $version = %!status<launcher><version>;
        my $driver  = $!driver;
        return self!say-what-is-wired($version) if %!enforcement;
        return say "321 is installed at $driver but '321 iz4 status' failed" if $driver.defined;
        return say "321 $version is installed, but wiring a harness needs {DRIVER-MIN-VERSION} or later"
                 ~ (@!legacy ?? '' !! ": iz4 finds no hooks of its own here, and wires none itself")
            if $!launcher.defined;

        my $own-agent = %*ENV<IZ4_AGENT_CMD>;
        say "  321, an agent launcher, is not installed: "
          ~ ($own-agent ?? "agent prompts go to your IZ4_AGENT_CMD ($own-agent)"
                        !! "suggest, review and test drafting need it, or your own IZ4_AGENT_CMD")
          ~ (@!legacy ?? '' !! ", and iz4 finds no hooks of its own here (iz4 leaves agent environments to a driver: docs/drivers.md)");
    }

    method !say-what-is-wired($version) {
        say "321 $version, an agent launcher, is installed: agent runs, suggest, review and test drafting go through it,";
        say "and it drives iz4 in every harness it knows and says how strongly it is enforced:";
        say "  $_" for driver-lines(%!enforcement);
    }

    #| The next steps for whatever is not in place, in the order that clears
    #| the most first: a file to work on, then the hooks, which are the one
    #| step that enforces anything, then the wording.
    method next-steps(--> List) {
        my %iz4     = %!status<iz4>;
        my $present = so %iz4<present>;
        my $want-hooks = $!driver.defined && %!status<hooks> ne 'guarded'
                      && so @(%!enforcement<harnesses> // []).grep({ .<detected> });
        # With no driver nothing can be enforced; where the repository is
        # set up for an agent, getting one is the first step.
        my $want-driver = !$!driver.defined && expected-integrations(:root($!root)).elems > 1;

        my @next;
        @next.push('iz4 init')  unless $present;
        @next.push('iz4 check') if $present && !%iz4<valid>;
        @next.push('321 iz4 install') if $want-hooks && $present;
        @next.push("install 321 {DRIVER-MIN-VERSION} or later (the environment driver), then: 321 iz4 install")
            if $want-driver && $present;
        for expected-integrations(:root($!root)) -> $file {          # the Claude entry points only where Claude is used
            my $status = %!status<integrations>{$file};
            @next.push(integration-next($file, $status)) unless $status eq 'current';
        }
        @next.push('321 iz4 install') if $want-hooks && !$present;
        @next.List;
    }
}
