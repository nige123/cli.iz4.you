# What a person sees while something slow runs: one line under the title,
# rewritten in place and wiped when the work ends.  A pipe gets nothing.
unit module IZ4::CLI::Progress;

use IZ4::Help;

#| What a person sees while the protecting tests run, so a slow test is
#| movement and not silence: one line as the run begins, the file under
#| test while it runs (overwritten by its result where tests run one at
#| a time), and each result as it lands with its time.  Only on a
#| terminal (or with IZ4_PROGRESS=1); into a pipe, nothing: what a tool
#| reads is byte for byte what it always was.  Callable when there is
#| nobody to tell.
#| What a person waiting on the protecting tests sees.  On a terminal,
#| one line, rewritten as the run moves and wiped when it ends, so the
#| screen that follows starts clean and nothing reads like a log.
#| IZ4_PROGRESS=1 asks instead for one line per test, left where it is,
#| for a pipe that wants the record.  Into a pipe with nothing asked,
#| nothing: what a tool reads is unchanged.
#| A live line cut to the terminal's width, so rewriting it in place
#| clears all of it: a line that wraps leaves its first row behind.
#| What is kept (a timer) stays whole; the rest gives way.
sub fit-line(Str $s, Str :$keep = '' --> Str) {
    state $cols = do {
        my $p = try run 'sh', '-c', 'stty size </dev/tty 2>/dev/null', :out, :err;
        my $w = ($p.defined ?? ($p.out.slurp(:close).words[1] // '') !! '');
        my $env = %*ENV<COLUMNS> // '';
        $w ~~ /^ \d+ $/ && $w >= 20 ?? +$w !! $env ~~ /^ \d+ $/ && $env >= 20 ?? +$env !! 80;
    };
    my $room = $cols - 1 - $keep.chars;
    ($s.chars <= $room ?? $s !! $s.substr(0, $room - 1) ~ '…') ~ $keep;
}

sub check-progress(--> Callable) is export {
    my $lines = (%*ENV<IZ4_PROGRESS> // '') eq '1';
    return Callable unless $lines || $*OUT.t;
    my ($total, $done, $t0) = 0, 0, now;
    my $full = diamond() eq '◈';
    my sub live(Str $s) { print "\r\e[2K" ~ $s; $*OUT.flush }
    my sub tests(Int $n) { "$n protecting test" ~ ($n == 1 ?? '' !! 's') }
    # a bar for work of known size: how much is done, of how much, and for how long
    my sub bar(Str $tail = '') {
        my $w = 20;
        my $f = $total ?? ($w * $done / $total).floor min $w !! 0;
        my $s = (now - $t0).Int;
        live(pretty(fit-line("  {($full ?? '█' !! '#') x $f}{($full ?? '░' !! '-') x ($w - $f)}  $done/{tests($total)}  {sprintf('%d:%02d', $s div 60, $s mod 60)}" ~ ($tail ?? "  $tail" !! ''))));
    }
    sub (%e) {
        given %e<kind> {
            when 'begin' {
                $total = %e<files>; $done = 0; $t0 = now;
                if $lines { say ''; say pretty("checking {tests($total)} from the candidate tree ...") }
                else { bar() }
            }
            when 'start' { bar("{%e<file>} running") unless $lines }
            when 'retry' {
                $total += %e<files>;
                my $what = "{%e<files>} failed beside the others: running {%e<files> == 1 ?? 'it' !! 'them'} alone ...";
                if $lines { say pretty("  $what") } else { bar($what) }
            }
            when 'done' {
                $done++;
                if $lines {
                    my $glyph = %e<outcome> eq 'passed' ?? '✓' !! %e<outcome> eq 'failed' ?? '✗' !! '?';
                    say pretty("  $glyph {%e<file>}  ({%e<invariants>.join(', ')})  {%e<outcome>}, {sprintf('%.1f', %e<seconds>)}s");
                }
                elsif $done >= $total { print "\r\e[2K"; $*OUT.flush }
                else { bar() }
            }
        }
    }
}

#| Who answers, in a word: the person's own command or 321.
sub agent-short(--> Str) is export { (%*ENV<IZ4_AGENT_CMD> // '').trim ?? 'IZ4_AGENT_CMD' !! '321' }

#| What a person waiting on an agent sees.  Its answer takes as long as
#| it takes, so there is no bar: one line under the title, a spinner,
#| what is asked and how long it has been, rewritten in place and wiped
#| when the answer comes.  Into a pipe, nothing: the work just runs.
sub while-waiting(Str $what, &work) is export {
    return work() unless $*OUT.t;
    my @frames = diamond() eq '◈' ?? <⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏> !! < | / - \\ >;
    my ($t0, $i) = now, 0;
    my $p = start { work() };
    while $p.status ~~ Planned {
        my $s = (now - $t0).Int;
        print "\r\e[2K" ~ pretty(fit-line("  {@frames[$i++ % @frames]} $what", :keep("  {sprintf('%d:%02d', $s div 60, $s mod 60)}")));
        $*OUT.flush;
        sleep 0.1;
    }
    print "\r\e[2K"; $*OUT.flush;
    $p.result;    # a failure is thrown here, as if the work had run in place
}
