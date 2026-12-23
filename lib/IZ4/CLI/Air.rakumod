# Copyright Nige Ltd. Author: Nigel Hamilton.
# A row of air round what iz4 says to a person: a blank line before the
# first thing written and after the last, on a terminal only.
unit module IZ4::CLI::Air;


#| A row of air above and below everything iz4 says to a person: the first
#| write is preceded by a blank line unless it brings its own, and the
#| last is followed by one.  Only on a terminal (or IZ4_COLOR=1, which
#| asks for the terminal's dress anywhere); a pipe gets the words alone.
class Air is IO::Handle {
    has IO::Handle $.inner is required;
    has Bool $!started = False;
    has Str  $!tail = '';
    method WRITE(Blob:D $data --> True) {
        my $s = $data.decode;
        # a live line that is wiped again leaves nothing on the screen: it starts no chunk
        if not $!started and $s.starts-with("\r") { $!inner.print($s); return True }
        unless $!started { $!started = True; $!inner.print("\n") unless $s.starts-with("\n") }
        $!tail = ($!tail ~ $s).substr(* - 2 max 0);
        $!inner.print($s);
        True;
    }
    method settle() { $!inner.print("\n") if $!started and not $!tail.ends-with("\n\n"); $!inner.flush }
    method flush() { $!inner.flush }
    method t() { $!inner.t }
}
sub air-on(--> Bool) {
    return True  if (%*ENV<IZ4_COLOR> // '') eq '1';
    return False if (%*ENV<IZ4_COLOR> // '') eq '0';
    $*OUT.t && (%*ENV<TERM> // '') ne 'dumb';
}
my $air;
#| Before a command runs: unbuffered output, and the air round what a
#| person reads.
sub open-with-air() is export {
    $*OUT.out-buffer = False;   # a closed pipe fails at the write, leaving nothing to flush at exit
    if air-on() { $air = Air.new(:inner($*OUT)); $air.encoding('utf8'); $*OUT = $air }
}
END { .settle with $air }
