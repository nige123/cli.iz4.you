# Where an IZ4 stands: what 'iz4 status' finds out, gathered once and said
# three ways (a document, records, a screen).  It runs the tests that name
# invariants, which is the one slow part, and says what it checked: file
# facts and test results, never that the software is safe.
unit module IZ4::Command::Status::Standing;

use IZ4::Settings;
use IZ4;
use IZ4::Intent::Document;
use IZ4::Git;
use IZ4::Gate;
use IZ4::CLI::Help;
use IZ4::CLI::Screen;
use IZ4::Gate::Evidence;
use IZ4::Agents::Launcher;
use IZ4::Agents::LegacyHook;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;
use IZ4::CLI::Progress;
use IZ4::CLI::Repository;
use IZ4::CLI::Marks;
use IZ4::CLI::Unseen;

#| How long ago, in a person's words.
sub ago(Str $iso --> Str) {
    my $then = try DateTime.new($iso);
    return 'earlier' without $then;
    my $seconds = (DateTime.now - $then).Int;
    return counted($seconds, 'second') ~ ' ago'              if $seconds < 60;
    return counted(($seconds / 60).Int, 'minute') ~ ' ago'   if $seconds < 3600;
    return counted(($seconds / 3600).Int, 'hour') ~ ' ago'   if $seconds < 86400;
    counted(($seconds / 86400).Int, 'day') ~ ' ago';
}

#| What one run of a test showed, as the row beside an invariant says it.
sub outcome-in-words(%check --> Str) {
    given %check<outcome> {
        when 'passed' { (%check<alongside> // '') eq 'failed' ?? 'passed alone, failed beside the others' !! 'passed' }
        when 'failed' { 'FAILED' }
        default       { "not run ($_)" }
    }
}

#| What a change to this invariant requires, where that is worth a word.
sub how-it-is-governed($inv --> Str) {
    return $inv.exploring ?? '; exploring' !! '' if $inv.card;
    $inv.protection ?? "; {$inv.protection}" !! '';      # a file in an earlier form
}

class Standing is export {
    has IO::Path $.path is required;      # the IZ4
    has          $.doc  is required;
    has Bool     $.checks-wanted = True;  # --no-checks reads the last run and runs nothing
    has Bool     $.recheck = False;       # run the tests even if nothing changed
    has Int      $.timeout = CHECK-TIMEOUT;
    has Str      $.check-cmd;             # as given; else the repository's own setting
    has Bool     $.quiet = False;         # a program is reading: no progress line

    has     $!began = now;
    has Str $!tree;
    has Str $!cmd;
    has     %!last;                       # the last run, while it still speaks for this tree
    has     @!checks;                     # each protecting test and its outcome
    has Bool $!ran = False;
    has Bool $!recorded = False;
    has Str  $!when = '';
    has      $!seconds;
    has     %!marks;
    has     %!evidence;
    has     %!change;                     # what is staged, and whether it touches a commitment
    has     $!driver;
    has     $!launcher;
    has Str $!launcher-version;
    has     $!wiring;                     # a Promise of what the driver says is wired
    has     %!enforcement;
    has     @!legacy;                     # hooks an earlier iz4 wrote
    has     @!unseen;
    has Str $!hook;

    method root(--> IO::Path) { $!path.parent }

    #| The project's own invariants; none while the file does not read.
    method own(--> List) { ($!doc.ok ?? $!doc.invariants.grep(*.id.defined) !! ()).List }

    #| How settled its promises are, in a word or two.
    method in-words(--> Str) {
        my @own = self.own;
        my $exploring = +@own.grep(*.exploring);
        return 'no promises of its own yet' unless @own;
        return 'exploring'   if $exploring == @own;
        return 'established' unless $exploring;
        "{@own - $exploring} of {+@own} established";
    }

    # ------------------------------------------------------------ finding out

    #| The last run while the tree is unchanged, else run now; --no-checks
    #| never runs.  The driver's answer about the wiring rides with the run:
    #| same tree, same 321, same answer.
    method recall-or-run-the-tests() {
        $!driver   = driver-binary();
        $!launcher = launcher-binary();
        $!launcher-version = $!launcher.defined ?? launcher-version($!launcher) !! Str;
        $!tree = $!doc.ok ?? tree-id(self.root) !! '';
        $!cmd  = check-command-for($!path, $!check-cmd);
        %!last = self!last-run-that-still-speaks;
        $!wiring = self!ask-about-the-wiring;     # asked now and read later, so it overlaps the tests

        if %!last && !$!recheck {
            @!checks   = %!last<checks>.list;
            $!recorded = True;
            $!when     = ago(%!last<at> // '');
        }
        elsif $!checks-wanted && $!doc.ok {
            @!checks = self!run-the-tests;
            $!ran    = True;
        }
        $!seconds = (now - $!began).round(0.1);
    }

    method !last-run-that-still-speaks(--> Hash) {
        return %() unless $!doc.ok;
        my %last = last-run(self.root, :tree($!tree));
        # a run made with another test command says nothing about this one
        return %() if %last && (%last<cmd> // '') ne ($!cmd // '');
        %last;
    }

    method !ask-about-the-wiring(--> Promise) {
        my $same-launcher = (%!last<launcher> // '') eq ($!launcher-version // '');
        return Promise.kept(%!last<enforcement> // %())
            if %!last && !$!recheck && $same-launcher && (%!last<enforcement>:exists);
        return Promise.kept(%()) unless $!driver.defined;
        my $driver = $!driver;
        my $root   = self.root;
        start { (try driver($driver, 'status', :$root)) // %() };
    }

    #| status is interactive and advisory: the tests run eight at a time
    #| unless IZ4_JOBS or the repository's 'git config iz4.jobs' says
    #| otherwise, and a failure is run again alone before it is called
    #| broken.  The gate, which holds commits, keeps the safe default of one.
    method !run-the-tests(--> List) {
        my $root = self.root;
        run-checks($!doc, $root, :timeout($!timeout), :cmd($!cmd), :jobs(check-jobs(:$root, :default(STATUS-JOBS))),
                   :progress($!quiet ?? Callable !! check-progress())).List;
    }

    method read-the-marks() {
        return mark-solid(%()) unless $!doc.ok;
        %!marks    = mark-states($!doc, self.root, :checks(@!checks));
        %!evidence = evidence-for($!doc, self.root);
        mark-solid(%!marks);
    }

    #| This change: what is staged, and whether it touches a commitment.
    method look-at-this-change() {
        return unless git($!path, 'rev-parse', '--git-dir')[0] == 0;
        my @staged = git($!path, 'diff', '--cached', '--name-only')[1].lines;
        %!change<staged> = @staged.elems;
        # an IZ4 edited but not staged is no part of "this change" yet: say so, or the row reads as "nothing changed"
        %!change<unstaged> = (try unstaged-of(self.root, (ROOT-NAME,))) // ();
        return unless @staged;

        my %gate = try run-gate(self.root, :staged, :!checks);
        return unless %gate;
        %!change<outcome>     = %gate<outcome>;
        %!change<changes>     = %gate<changes>.elems;
        %!change<protections> = %gate<protections>.elems;
        %!change<touches>     = %gate<touches>.List;
        %!change<approval>    = %gate<approval><status>;
    }

    #| How agents are held to the IZ4: the level a driver reports, else what
    #| an earlier iz4 wired.  What was just run is remembered with it.
    method hear-about-the-wiring() {
        %!enforcement = await $!wiring;
        record-checks(self.root, @!checks, :tree($!tree), :enforcement(%!enforcement),
                      :launcher($!launcher-version), :cmd($!cmd // '')) if $!ran;
        @!legacy = legacy-hooks(:root(self.root));
        @!unseen = unseen-of(self.root)<items>.keys.sort;
        $!hook   = commit-hook-state(self.root);
    }

    # ------------------------------------------------------------ what was found

    method level(--> Str) { %!enforcement ?? driver-level(%!enforcement) !! @!legacy ?? 'aware' !! 'none' }

    #| How many of its own stand at each mark.
    method counts(--> Hash) {
        my %count;
        %count{%!marks{.id}}++ for self.own;
        %count;
    }
    method held(--> Int)         { self.counts<held> // 0 }
    method held-percent(--> Int) { my @own = self.own; @own ?? (100 * self.held / @own).round !! 0 }

    #| One row for each invariant of its own: its mark, and what shows it.
    method invariants(--> List) {
        my %tests-of;      # an invariant's name -> the tests that name it
        for @!checks -> %check { %tests-of{$_}.push(%check) for |(%check<invariants> // ()) }
        self.own.map(-> $inv {
            my @tests = |(%tests-of{$inv.id} // ());
            %( id         => $inv.id,
               mark       => %!marks{$inv.id},
               evidence   => self!evidence-in-words($inv, @tests) ~ how-it-is-governed($inv),
               protection => $!doc.protection-of($inv.id),
               stage      => ($inv.card ?? stage-of($inv.change // CHANGE-SIGNED) !! $!doc.protection-of($inv.id)),
               checks     => @tests.List );
        }).List;
    }

    method !evidence-in-words($inv, @tests --> Str) {
        return @tests.map({ "{.<file>} {outcome-in-words($_)}" }).join(', ') if @tests;
        my $files = (%!evidence<files>{$inv.id} // ()).join(', ');
        given %!evidence<state>{$inv.id} // 'none' {
            when 'named' { ($!checks-wanted ?? 'named by ' !! 'not checked; named by ') ~ $files }
            when 'none'  { 'no test yet' }
            default      { "a $_ test, not yet real" }
        }
    }

    #| What to do next, in the order that clears the most.
    method next-steps(--> List) {
        my @own = self.own;
        my @next;
        @next.push('iz4 check') unless $!doc.ok;
        # a failing test is never a reason to send anyone to approve: the promise stands as written until a person changes it
        @next.push("make {.<file>} pass   ({.<invariants>.join(', ')} is broken; the promise stands as written)")
            for @!checks.grep({ .<outcome> eq 'failed' }).head(1);
        my @collided = @!checks.grep({ (.<alongside> // '') eq 'failed' });
        @next.push("git config iz4.jobs 1   ({counted(+@collided, 'test')} failed beside the others and passed alone: run them one at a time)")
            if @collided;
        @next.push('iz4 approve --staged') if (%!change<outcome> // '') eq 'agreement-required';
        @next.push('iz4 status') if !$!checks-wanted && !$!recorded && @own;
        @next.push('iz4 test') if @own.grep({ (%!evidence<state>{.id} // 'none') eq 'none' });
        @next.push('321 iz4 install') if self!a-harness-waits-to-be-wired;
        @next.push('iz4 seen') if @!unseen;
        @next.List;
    }

    method !a-harness-waits-to-be-wired(--> Bool) {
        return False unless $!driver.defined && self.level ne 'guarded' && %!enforcement;
        so @(%!enforcement<harnesses> // []).grep({ .<detected> });
    }

    method !all-held(--> Bool) {
        my @own = self.own;
        so @own && self.held == @own && $!doc.foundation-intact && (%!change<outcome> // 'pass') eq 'pass';
    }

    # ------------------------------------------------------------ said three ways

    #| The document a program reads (--json).
    method document(--> Hash) {
        %( schema       => 'iz4-status/1',
           iz4          => %( present  => True,
                              file     => $!path.Str,
                              valid    => $!doc.ok,
                              form     => $!doc.form,
                              mode     => $!doc.mode,
                              standing => self.in-words ),
           foundation   => %( intact => $!doc.foundation-intact, status => $!doc.foundation-status ),
           invariants   => self.invariants,
           counts       => self.counts,
           held_percent => self.held-percent,
           change       => %!change,
           agents       => %( level => self.level, launcher => $!launcher-version ),
           checks       => %( ran      => $!ran,
                              recorded => $!recorded,
                              at       => (%!last<at> // Str),
                              count    => @!checks.elems,
                              seconds  => $!seconds ),
           unseen       => @!unseen.List,
           next         => self.next-steps,
           commits      => %( hook => $!hook ) );
    }

    #| One result, three forms: the document, the records (pinned by t/29),
    #| and the screen under the title already shown.
    method fill(Screen $sc) {
        my @invariants = self.invariants;
        my @next       = self.next-steps;
        $sc.doc = self.document;
        $sc.record('foundation', $!doc.foundation-intact ?? 'held' !! 'changed');
        $sc.record('invariant', .<id>, .<mark> // 'unknown', .<evidence>) for @invariants;
        $sc.record('unseen', $_) for @!unseen;
        $sc.record('next', @next[0]) if @next;

        $sc.rows(['foundation' => $!doc.foundation-intact
            ?? 'held, word for word'
            !! "CHANGED: {$!doc.foundation-status}; iz4 foundation restore puts it back"]);
        self!say-the-invariants($sc, @invariants);
        $sc.rows(['unseen' => "{+@!unseen} exploring change{s-for(+@!unseen)} no person has seen yet"]) if @!unseen;
        $sc.table(self!work-table);
        $sc.note('file facts and test results, never that the software is safe');
        $sc.next(@next);
        # when every one of them held, say so plainly, last
        $sc.note("All held: {+self.own} of {+self.own} invariants by their tests"
            ~ ($!ran ?? ' just now' !! ' at the last run') ~ ', and the foundation word for word.') if self!all-held;
    }

    method !say-the-invariants(Screen $sc, @invariants) {
        my @own = self.own;
        return $sc.rows(['file' => "{+$!doc.errors} errors; iz4 check lists them"]) unless $!doc.ok;
        return $sc.rows(['invariants' => 'none of your own yet']) unless @own;

        my $domain = $!doc.domain;
        my %count  = self.counts;
        my $width  = @own.map({ short-name(.id, $domain).chars }).max;
        my $others = <promised broken unknown>.grep({ %count{$_} }).map({ ", {%count{$_}} $_" }).join;
        $sc.lines(pretty(sprintf('%-13s %s', 'invariants', "{+@own} of your own: {self.held-percent}% held ({self.held})" ~ $others)),
                  |@invariants.map({ sprintf('  %s %-*s  %s', mark-shown(.<id>), $width, short-name(.<id>, $domain), .<evidence>) }));
        # the key to the marks, right under the rows that use them
        $sc.lines(pretty('  ' ~ marks-legend())) if pretty-on();
    }

    #| The standing of the work, as a table: what, where it stands, and the detail.
    method !work-table(--> Array) {
        my @rows;
        @rows.append: self!change-rows;
        @rows.append: self!commits-rows;
        @rows.push:   self!agents-row;
        @rows.push:   self!checked-row;
        @rows;
    }

    method !change-rows(--> List) {
        return () unless %!change;
        my $staged = %!change<staged>;
        my @rows;
        @rows.push: ['this change', $staged ?? "{counted($staged, 'file')} staged" !! 'nothing staged', self!what-this-change-alters];
        @rows.push: ['not staged', "{%!change<unstaged>.join(', ')} edited", "no part of this change yet: git add {%!change<unstaged>.join(' ')}"]
            if %!change<unstaged>;
        @rows.List;
    }

    method !what-this-change-alters(--> Str) {
        return '' unless %!change<staged> && %!change<outcome>;
        my $changes     = %!change<changes>;
        my $protections = %!change<protections>;
        return "{counted($changes, 'change')} to what it promises, $protections to a protection: {%!change<outcome>}"
            if $changes || $protections;

        my $domain  = $!doc.domain;
        my @touched = %!change<touches>.map({ short-name(.<id>, $domain) });
        # by name when a few, else how many: iz4 review --offline --staged lists them
        'no commitment changed' ~ do given +@touched {
            when 0    { '' }
            when 1..3 { "; touches {@touched.join(', ')}" }
            default   { "; touches $_ by their words" }
        };
    }

    #| What is actually enforced at a commit, as a fact about the hook Git would run.
    method !commits-rows(--> List) {
        given $!hook {
            when 'enforce'  { (['commits', 'checked', 'the commit hook asks you before a promise changes'],) }
            when 'advisory' { (['commits', 'reported, not held', 'iz4 gate install --enforce makes the hook wait for you'],) }
            when 'none'     { (['commits', 'not checked', 'no commit hook runs the gate here: iz4 gate install --enforce'],) }
            default         { () }
        }
    }

    method !agents-row(--> Array) {
        my $level   = self.level;
        my $version = $!launcher-version;
        return ['agents', 'nothing wired', $!launcher.defined ?? "321 $version is installed: 321 iz4 install" !! '321 is not installed']
            if $level eq 'none';
        ['agents', $level ~ ($version ?? ", via 321 $version" !! ', hooks an earlier iz4 wrote'), 'iz4 agent status has the detail'];
    }

    method !checked-row(--> Array) {
        my $tests = counted(+@!checks, 'test');
        return ['checked', "$tests just now, {$!seconds}s", ''] if $!ran;
        return ['checked', "$tests, $!when", 'nothing has changed since; --recheck runs them again'] if $!recorded;
        ['checked', 'nothing ran', '--no-checks'];
    }
}
