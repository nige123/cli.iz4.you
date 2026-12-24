# Copyright Nige Ltd. Author: Nigel Hamilton.
# Handing the terminal to another program for a while: the person's editor,
# a pager, or iz4's own commands where they already ask their questions
# well (iz4 add, iz4 test).  The full screen leaves first and comes back
# after, so each program has the terminal to itself.
unit module IZ4::TUI::HandOver;

use IZ4;
use IZ4::TUI::Words;
use IZ4::Words;

#| The person's editor, opened at a line of a file.
sub edit-at(IO::Path $file, Int $line = 1) is export {
    my @editor = (%*ENV<VISUAL> || %*ENV<EDITOR> || 'vi').words;
    run |@editor, "+$line", $file.Str;
}

#| Text to read, in the person's pager; without one, on the screen until
#| they press enter.
sub read-in-the-pager(Str $text) is export {
    my @pager = (%*ENV<PAGER> || 'less').words;
    @pager.push('-R') if @pager.head eq 'less';
    if have-program(@pager.head) {
        my $p = run |@pager, :in;
        $p.in.print($text);
        $p.in.close;
        return;
    }
    print $text;
    wait-for-enter();
}

#| iz4 itself, run as a command with the terminal: the same iz4 that is
#| running now, whether a single file or a checkout.  The person reads what
#| it says before the full screen comes back.
sub run-iz4(*@words) is export {
    run |iz4-itself(), |@words;
    wait-for-enter();
}

#| What an iz4 command prints, to show in the pager.
sub output-of-iz4(*@words --> Str) is export {
    my $p = run |iz4-itself(), |@words, :out, :err, :env(%(|%*ENV, IZ4_COLOR => '1'));
    $p.out.slurp(:close) ~ $p.err.slurp(:close);
}

#| What git prints in a repository, to show in the pager.
sub output-of-git(IO::Path $root, *@words --> Str) is export {
    my $p = run 'git', '-C', $root.Str, '-c', 'color.ui=always', |@words, :out, :err;
    $p.out.slurp(:close) ~ $p.err.slurp(:close);
}

#| git commit, with the terminal: the person's editor for the message, and
#| the gate's own words if it holds the commit.
sub commit-with-git(IO::Path $root) is export {
    run 'git', '-C', $root.Str, 'commit';
    wait-for-enter();
}

sub wait-for-enter() is export {
    say '';
    say phrase('tui.press-to-return');
    $*IN.get;
}

#| How to run this very iz4 again: the file itself when it is one, else
#| Raku with this checkout's lib.
sub iz4-itself(--> List) {
    my $self = $*PROGRAM.resolve.Str;
    return ($self,) if program-is-binary();
    my $checkout = own-checkout();
    $checkout ?? ($*EXECUTABLE.Str, '-I', $checkout.add('lib').Str, $self) !! ($*EXECUTABLE.Str, $self);
}

sub have-program(Str $name --> Bool) {
    so %*ENV<PATH>.split(':').first({ .IO.add($name).x });
}
