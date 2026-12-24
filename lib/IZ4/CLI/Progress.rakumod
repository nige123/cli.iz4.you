# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a person sees while something slow runs: one line under the title,
# rewritten in place and wiped when the work ends.  A pipe gets nothing.
unit module IZ4::CLI::Progress;

use IZ4::Settings;
use IZ4::CLI::Help;
use IZ4::CLI::Words;
use IZ4::Words;

# ------------------------------------------------------------ the live line

#| Write over the live line.  Nothing is left behind when the work ends.
sub rewrite-line(Str $line) { print "\r\e[2K" ~ $line; $*OUT.flush }
sub wipe-line()             { rewrite-line('') }

#| Minutes and seconds, as a timer shows them.
sub clock(Int $seconds --> Str) is export { sprintf('%d:%02d', $seconds div 60, $seconds mod 60) }

#| Whether this terminal shows more than plain ASCII.
sub draws-well(--> Bool) { diamond() eq BRAND-MARK }

#| How wide the terminal is: what it says, else COLUMNS, else SCREEN-WIDTH.  Asked once.
sub terminal-width(--> Int) {
    state $width = do {
        my $stty = try run 'sh', '-c', 'stty size </dev/tty 2>/dev/null', :out, :err;
        my $said = $stty.defined ?? ($stty.out.slurp(:close).words[1] // '') !! '';
        usable-width($said) // usable-width(%*ENV<COLUMNS> // '') // SCREEN-WIDTH;
    };
}
sub usable-width(Str $columns --> Int) { $columns ~~ /^ \d+ $/ && $columns >= NARROWEST-SCREEN ?? +$columns !! Int }

#| A live line cut to the terminal's width, so rewriting it in place
#| clears all of it: a line that wraps leaves its first row behind.
#| What is kept (a timer) stays whole; the rest gives way.
sub fit-line(Str $line, Str :$keep = '' --> Str) {
    my $room = terminal-width() - 1 - $keep.chars;
    ($line.chars <= $room ?? $line !! $line.substr(0, $room - 1) ~ '…') ~ $keep;
}

# ------------------------------------------------------------ the tests

#| The run of the protecting tests, as a person watching it sees it: a bar
#| for work of known size, how much is done, and for how long.
class TestProgress {
    has Bool $.as-lines;                    # one line per test, left where it is
    has      $!total = 0;
    has      $!done  = 0;
    has      $!began = now;
    has Str  $!full  = draws-well() ?? '█' !! '#';
    has Str  $!empty = draws-well() ?? '░' !! '-';

    #| Each thing the run reports as it happens.
    method hears(%event) {
        given %event<kind> {
            when 'begin' { self!begins(%event) }
            when 'start' { self!bar("{%event<file>} running") unless $!as-lines }
            when 'retry' { self!retries(%event) }
            when 'done'  { self!one-done(%event) }
        }
    }

    method !begins(%event) {
        $!total = %event<files>;
        $!done  = 0;
        $!began = now;
        return self!bar() unless $!as-lines;
        say '';
        say pretty(phrase('cli.checking-from-the-candidate', tests => tests($!total)));
    }

    #| A test that failed beside the others is run again alone before it is called broken.
    method !retries(%event) {
        $!total += %event<files>;
        my $what = phrase('cli.retries.failed-beside-the-others', event => %event<files>, it-or-them => %event<files> == 1 ?? 'it' !! 'them');
        $!as-lines ?? say(pretty("  $what")) !! self!bar($what);
    }

    method !one-done(%event) {
        $!done++;
        return say pretty(result-line(%event)) if $!as-lines;
        return wipe-line() if $!done >= $!total;
        self!bar();
    }

    method !bar(Str $tail = '') {
        my $width  = PROGRESS-BAR-WIDTH;
        my $filled = $!total ?? ($width * $!done / $!total).floor min $width !! 0;
        my $drawn  = ($!full x $filled) ~ ($!empty x ($width - $filled));
        my $timer  = clock((now - $!began).Int);
        rewrite-line(pretty(fit-line("  $drawn  {$!done}/{tests($!total)}  $timer" ~ ($tail ?? "  $tail" !! ''))));
    }
}

sub tests($n --> Str) { phrase('cli.protecting-tests', :$n) }

sub result-line(%event --> Str) {
    my $glyph = do given %event<outcome> {
        when 'passed' { DONE-MARK }
        when 'failed' { FAILED-MARK }
        default       { UNSURE-MARK }
    };
    "  $glyph {%event<file>}  ({%event<invariants>.join(', ')})  {%event<outcome>}, {sprintf('%.1f', %event<seconds>)}s";
}

#| What a person waiting on the protecting tests sees.  On a terminal,
#| one line, rewritten as the run moves and wiped when it ends, so the
#| screen that follows starts clean and nothing reads like a log.
#| IZ4_PROGRESS=1 asks instead for one line per test, left where it is,
#| for a pipe that wants the record.  Into a pipe with nothing asked,
#| nothing: what a tool reads is unchanged.  Callable when there is nobody
#| to tell.
sub check-progress(--> Callable) is export {
    my $as-lines = (%*ENV<IZ4_PROGRESS> // '') eq '1';
    return Callable if not $as-lines and not $*OUT.t;
    my $progress = TestProgress.new(:$as-lines);
    sub (%event) { $progress.hears(%event) }
}

# ------------------------------------------------------------ an agent

#| Who answers, in a word: the person's own command or 321.
sub agent-short(--> Str) is export { (%*ENV<IZ4_AGENT_CMD> // '').trim ?? 'IZ4_AGENT_CMD' !! '321' }

#| What a person waiting on an agent sees.  Its answer takes as long as
#| it takes, so there is no bar: one line under the title, a spinner,
#| what is asked and how long it has been, rewritten in place and wiped
#| when the answer comes.  Into a pipe, nothing: the work just runs.
sub while-waiting(Str $what, &work) is export {
    return work() unless $*OUT.t;
    my @frames = draws-well() ?? <⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏> !! < | / - \\ >;
    my ($began, $turn) = now, 0;
    my $answer = start { work() };
    while $answer.status ~~ Planned {
        my $timer = clock((now - $began).Int);
        rewrite-line(pretty(fit-line("  {@frames[$turn++ % @frames]} $what", :keep("  $timer"))));
        sleep SPINNER-PAUSE;
    }
    wipe-line();
    $answer.result;    # a failure is thrown here, as if the work had run in place
}
