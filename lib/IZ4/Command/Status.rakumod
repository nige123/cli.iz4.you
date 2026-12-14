# iz4 status: one screen that says where things stand.
unit module IZ4::Command::Status;

use IZ4;
use IZ4::Document;
use IZ4::Register;
use IZ4::Git;
use IZ4::Gate;
use IZ4::Help;
use IZ4::Screen;
use IZ4::Evidence;
use IZ4::Launcher;
use IZ4::LegacyHook;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::CLI::Repository;
use IZ4::CLI::Marks;
use IZ4::CLI::Unseen;

#| How long ago, in a person's words.
sub ago(Str $iso --> Str) {
    my $then = try DateTime.new($iso); return 'earlier' without $then;
    my $s = (DateTime.now - $then).Int;
    my sub n(Int $k, Str $unit) { "$k {$unit}{$k == 1 ?? '' !! 's'} ago" }
    $s < 60 ?? n($s, 'second') !! $s < 3600 ?? n(($s / 60).Int, 'minute') !! $s < 86400 ?? n(($s / 3600).Int, 'hour') !! n(($s / 86400).Int, 'day');
}

#| One screen: where things stand.  The foundation, each invariant with its
#| mark, what is staged and whether it changes a commitment, how agents are
#| wired, and the one command that comes next.  It runs the tests that
#| name invariants (the one slow part; --no-checks reads the last run) and
#| says what it checked, which is file facts and test results, never that
#| the software is safe.
sub status-command(Bool :$json = False, Bool :$checks is copy = True, Bool :$no-checks = False, Bool :$recheck = False, Int :$timeout = 300,
                   Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str, Str :$file, Bool :brief($brief-flag) = False) is export {
    my $brief = brief-wanted($brief-flag) && !$json;
    two-machine-forms() if $json && $brief-flag;
    $checks = False if $no-checks;   # --no-checks reads as a person writes it; --/checks is Raku's spelling
    my IO::Path $path = (try resolve-target($file)) // IO::Path;
    without $path {
        if $brief { note "iz4 status: no IZ4 here; 'iz4 init' starts one"; return 0 }
        if $json { say json-encode(%( schema => 'iz4-status/1', iz4 => %( present => False ), next => ('iz4 init',).List )) }
        else { calm('No IZ4 here', 'Nothing in this directory or its parents says what the software is for.', :next(['init' => 'start one'])) }
        return 0;
    }
    my $root = $path.parent;
    my $doc  = check-doc($path);
    my $name = display-name($path);
    my $t0   = now;
    my @own = $doc.ok ?? $doc.invariants.grep(*.id.defined) !! ();
    my $standing = !@own ?? 'no promises of its own yet' !! @own.grep(*.exploring) == @own ?? 'exploring' !! !@own.grep(*.exploring) ?? 'established' !! "{+@own.grep({ !.exploring })} of {+@own} established";
    # the title first, so the screen begins with it; the tests report under it while they run and clear the line when done
    my $sc = Screen.new(:command<status>, :context("$name, $standing"));
    unless $json || $brief {
        say $sc.title-line;
        say '';
    }
    # agents: the level a driver reports, asked for now and read later, so it overlaps the tests
    my $driver = driver-binary();
    my $bin    = launcher-binary();
    my $launcher-version = $bin.defined ?? launcher-version($bin) !! Str;
    # the checks: the last run while the tree is unchanged, else run now; --no-checks never runs.
    # The driver's answer about the wiring rides with the run: same tree, same 321, same answer.
    my @checks; my $ran = False; my $recorded = False; my $when = '';
    my $tree = $doc.ok ?? tree-id($root) !! '';
    my $cmd = $check-cmd // do { my ($rc, $out, $) = git($path, 'config', '--get', 'iz4.checkCmd'); $rc == 0 && $out.trim ne '' ?? $out.trim !! Str };
    my %last = $doc.ok ?? last-run($root, :$tree) !! %();
    %last = %() if %last && (%last<cmd> // '') ne ($cmd // '');
    my %enf;
    my $cached-enf = %last && !$recheck && (%last<launcher> // '') eq ($launcher-version // '') && (%last<enforcement>:exists);
    my $enf-p = $cached-enf ?? Promise.kept(%last<enforcement> // %())
             !! $driver.defined ?? start { (try driver($driver, 'status', :$root)) // %() } !! Promise.kept(%());
    if %last && !$recheck { @checks = %last<checks>.list; $recorded = True; $when = ago(%last<at> // '') }
    elsif $checks && $doc.ok {
        # status is interactive and advisory: the tests run eight at a time unless IZ4_JOBS or the
        # repository's 'git config iz4.jobs' says otherwise, and a failure is run again alone before
        # it is called broken; the gate, which holds commits, keeps the runtime's safe default of one
        @checks = run-checks($doc, $root, :$timeout, :$cmd, :jobs(check-jobs(:$root, :default(8))), # a hook at a terminal shows the one wiped line while tests run; a pipe gets nothing
                      :progress($json || ($brief && !$*OUT.t) ?? Callable !! check-progress()));
        $ran = True;
    }
    my $secs = (now - $t0).round(0.1);
    my %state = $doc.ok ?? mark-states($doc, $root, :@checks) !! %();
    mark-solid(%state);
    my %ev = $doc.ok ?? evidence-for($doc, $root) !! %();
    my %by-id; for @checks -> %c { %by-id{$_}.push(%c) for |(%c<invariants> // ()) }
    my %count; %count{%state{.id}}++ for @own;
    my @inv = @own.map(-> $inv {
        my @c = |(%by-id{$inv.id} // ());
        my $note = do if @c { @c.map({ "{.<file>} " ~ (.<outcome> eq 'passed' ?? ((.<alongside> // '') eq 'failed' ?? 'passed alone, failed beside the others' !! 'passed') !! .<outcome> eq 'failed' ?? 'FAILED' !! "not run ({.<outcome>})") }).join(', ') }
                      elsif (%ev<state>{$inv.id} // 'none') eq 'named' { ($checks ?? 'named by ' !! 'not checked; named by ') ~ (%ev<files>{$inv.id} // ()).join(', ') }
                      elsif (%ev<state>{$inv.id} // 'none') ne 'none' { "a {%ev<state>{$inv.id}} test, not yet real" }
                      else { 'no test yet' };
        %( id => $inv.id, mark => %state{$inv.id}, evidence => $note ~ ($inv.card ?? ($inv.exploring ?? '; exploring' !! '') !! ($inv.protection ?? "; {$inv.protection}" !! '')), protection => $doc.protection-of($inv.id), stage => ($inv.card ?? stage-of($inv.change // CHANGE-SIGNED) !! $doc.protection-of($inv.id)), checks => @c.List );
    });
    # this change: what is staged, and whether it touches a commitment
    my %change;
    if git($path, 'rev-parse', '--git-dir')[0] == 0 {
        my ($rc, $out, $) = git($path, 'diff', '--cached', '--name-only');
        my @staged = $out.lines;
        %change<staged> = @staged.elems;
        # an IZ4 edited but not staged is no part of "this change" yet: say so, or the row reads as "nothing changed"
        %change<unstaged> = (try unstaged-of($root, (ROOT-NAME,))) // ();
        if @staged {
            my %g = try run-gate($root, :staged, :!checks);
            if %g { %change<outcome> = %g<outcome>; %change<changes> = %g<changes>.elems; %change<protections> = %g<protections>.elems;
                   %change<touches> = %g<touches>.List; %change<approval> = %g<approval><status> }
        }
    }
    # agents: the level a driver reports, else what an earlier iz4 wired
    %enf = await $enf-p;
    record-checks($root, @checks, :$tree, :enforcement(%enf), :launcher($launcher-version), :cmd($cmd // '')) if $ran;
    my @legacy = legacy-hooks(:$root);
    my $level = %enf ?? driver-level(%enf) !! @legacy ?? 'aware' !! 'none';
    my %agents = level => $level, launcher => $launcher-version;
    # the one next step, in the order that clears the most
    my @next;
    @next.push('iz4 check') unless $doc.ok;
    # a failing test is never a reason to send anyone to approve: the promise stands as written until a person changes it
    @next.push("make {.<file>} pass   ({.<invariants>.join(', ')} is broken; the promise stands as written)") for @checks.grep({ .<outcome> eq 'failed' }).head(1);
    my @collided = @checks.grep({ (.<alongside> // '') eq 'failed' });
    @next.push("git config iz4.jobs 1   ({+@collided} test{+@collided == 1 ?? '' !! 's'} failed beside the others and passed alone: run them one at a time)") if @collided;
    @next.push('iz4 approve --staged') if (%change<outcome> // '') eq 'agreement-required';
    @next.push('iz4 status') if !$checks && !$recorded && @own;
    @next.push('iz4 test') if @own.grep({ (%ev<state>{.id} // 'none') eq 'none' });
    @next.push('321 iz4 install') if $driver.defined && $level ne 'guarded' && %enf && so @(%enf<harnesses> // []).grep({ .<detected> });
    my @unseen = unseen-of($path.parent)<items>.keys.sort;
    @next.push('iz4 seen') if @unseen;
    my $held-pct = @own ?? (100 * (%count<held> // 0) / @own).round !! 0;
    my $hook = commit-hook-state($path.parent);
    my %s = schema => 'iz4-status/1', iz4 => %( present => True, file => $path.Str, valid => $doc.ok, form => $doc.form, mode => $doc.mode, standing => $standing ),
            foundation => %( intact => $doc.foundation-intact, status => $doc.foundation-status ),
            invariants => @inv.List, counts => %count, held_percent => $held-pct, change => %change, agents => %agents,
            checks => %( ran => $ran, recorded => $recorded, at => (%last<at> // Str), count => @checks.elems, seconds => $secs ),
            unseen => @unseen.List, next => @next.List, commits => %( hook => $hook );
    # one result, three forms: the document, the records (pinned by t/29), the screen under the title already shown
    $sc.doc = %s;
    $sc.record('foundation', $doc.foundation-intact ?? 'held' !! 'changed');
    $sc.record('invariant', .<id>, .<mark> // 'unknown', .<evidence>) for @inv;
    $sc.record('unseen', $_) for @unseen;
    $sc.record('next', @next[0]) if @next;
    $sc.rows(['foundation' => $doc.foundation-intact ?? 'held, word for word' !! "CHANGED: {$doc.foundation-status}; iz4 foundation restore puts it back"]);
    if !$doc.ok { $sc.rows(['file' => "{+$doc.errors} errors; iz4 check lists them"]) }
    elsif !@own { $sc.rows(['invariants' => 'none of your own yet']) }
    else {
        my $w = @own.map({ .id.subst('.' ~ ($doc.domain // ''), '') }).map(*.chars).max;
        $sc.lines(pretty(sprintf('%-13s %s', 'invariants', "{+@own} of your own: $held-pct% held ({%count<held> // 0})" ~ <promised broken unknown>.grep({ %count{$_} }).map({ ", {%count{$_}} $_" }).join)),
                  |@inv.map({ sprintf('  %s %-*s  %s', mark-shown(.<id>), $w, .<id>.subst('.' ~ ($doc.domain // ''), ''), .<evidence>) }));
        # the key to the marks, right under the rows that use them
        $sc.lines(pretty('  ' ~ marks-legend())) if pretty-on();
    }
    $sc.rows(['unseen' => "{+@unseen} exploring change{@unseen == 1 ?? '' !! 's'} no person has seen yet"]) if @unseen;
    # the standing of the work, as a table: what, where it stands, and the detail
    my @rows;
    if %change {
        @rows.push: ['this change', !%change<staged> ?? 'nothing staged' !! "{%change<staged>} file{%change<staged> == 1 ?? '' !! 's'} staged",
                    !%change<staged> || !%change<outcome> ?? ''
                    !! %change<changes> || %change<protections>
                        ?? "{%change<changes>} change{%change<changes> == 1 ?? '' !! 's'} to what it promises, {%change<protections>} to a protection: {%change<outcome>}"
                        !! 'no commitment changed' ~ do given +%change<touches> {
                               # by name when a few, else how many: iz4 review --offline --staged lists them
                               when 0      { '' }
                               when 1..3   { "; touches {%change<touches>.map(*.<id>.subst('.' ~ ($doc.domain // ''), '')).join(', ')}" }
                               default     { "; touches $_ by their words" }
                           }];
        @rows.push: ['not staged', "{%change<unstaged>.join(', ')} edited", "no part of this change yet: git add {%change<unstaged>.join(' ')}"] if %change<unstaged>;
    }
    # what is actually enforced at a commit, as a fact about the hook Git would run
    given $hook {
        when 'enforce'  { @rows.push: ['commits', 'checked', 'the commit hook asks you before a promise changes'] }
        when 'advisory' { @rows.push: ['commits', 'reported, not held', 'iz4 gate install --enforce makes the hook wait for you'] }
        when 'none'     { @rows.push: ['commits', 'not checked', 'no commit hook runs the gate here: iz4 gate install --enforce'] }
    }
    @rows.push: ['agents', $level eq 'none' ?? 'nothing wired' !! "$level" ~ (%agents<launcher> ?? ", via 321 {%agents<launcher>}" !! ', hooks an earlier iz4 wrote'),
                 $level eq 'none' ?? ($bin.defined ?? "321 {%agents<launcher>} is installed: 321 iz4 install" !! '321 is not installed') !! 'iz4 agent status has the detail'];
    my $tests = "{+@checks} test{+@checks == 1 ?? '' !! 's'}";
    @rows.push: ['checked', $ran ?? "$tests just now, {$secs}s" !! $recorded ?? "$tests, $when" !! 'nothing ran',
                 $ran ?? '' !! $recorded ?? 'nothing has changed since; --recheck runs them again' !! '--no-checks'];
    $sc.table(@rows);
    $sc.note('file facts and test results, never that the software is safe');
    $sc.next(@next);
    # when every one of them held, say so plainly, last
    if @own && (%count<held> // 0) == @own && $doc.foundation-intact && (%change<outcome> // 'pass') eq 'pass' {
        $sc.note("All held: {+@own} of {+@own} invariants by their tests" ~ ($ran ?? ' just now' !! ' at the last run') ~ ', and the foundation word for word.');
    }
    print $sc.render(form-of(:$json, :$brief), :!title);
    0;
}
