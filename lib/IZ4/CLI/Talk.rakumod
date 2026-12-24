# Copyright Nige Ltd. Author: Nigel Hamilton.
# How a command talks with a person: asking, telling, the shape of a short
# answer, and the one-line refusal when something they typed cannot be done.
unit module IZ4::CLI::Talk;

use IZ4::Settings;
use IZ4;
use IZ4::CLI::Help;
use IZ4::CLI::Screen;
use IZ4::CLI::Words;
use IZ4::Words;

#| Stop the command with a mistake a person can put right: said in one
#| line, with exit code 1, by whatever is running the command.
sub user-error(Str $message) is export { X::IZ4.new(:$message).throw }

#| The pipeline form: --brief on the command line, or IZ4_BRIEF=1.  Stdout
#| is the result alone, one tab-separated record per line, no title,
#| colour or next; a failure is one line on stderr and the exit code.
sub brief-wanted(Bool $flag --> Bool) is export { $flag || (%*ENV<IZ4_BRIEF> // '') eq '1' }
sub brief-mode(--> Bool) is export { brief-wanted(so @*ARGS.grep('--brief')) }
sub two-machine-forms() is export { note phrase('cli.two-machine-forms'); exit 2 }

#| Coaching needs a person: a terminal on both ends, or IZ4_INTERACTIVE=1
#| (tests script the answers).  Scripts and CI never get a question.
#| Agreement is stricter: see person-here.
sub interactive(--> Bool) is export {
    with %*ENV<IZ4_INTERACTIVE> { return $_ ne '0' && $_ ne '' }
    $*IN.t && $*OUT.t;
}

#| Agreeing to a change of intent takes a real terminal on both ends, and
#| no setting says otherwise: a pipe is never a person.  A program can
#| still open a terminal of its own, so this raises the bar and proves
#| nobody's presence; only a key that needs a person's touch would.
sub person-here(--> Bool) is export { $*IN.t && $*OUT.t }

#| Put a question and read the answer.  No answer at all (the end of input)
#| is an undefined Str, so a caller can tell it from an empty line.
sub ask(Str $prompt --> Str) is export {
    print $prompt;
    my $line = read-line();
    print "\n" unless $*IN.t;     # keep scripted transcripts readable
    $line // Str;                 # end of input: no answer
}

#| A question a person answers with Enter or y, n, or q to stop: 'yes',
#| 'no' or 'quit'.  No answer at all stops, as a closed terminal should.
sub yes-no-or-quit(Str $question --> Str) is export {
    my $answer = (ask("$question [Y/n/q] ") // 'q').trim.lc;
    return 'quit' if $answer.starts-with('q');
    return 'no'   if $answer.starts-with('n');
    'yes';
}

#| One line from standard input, read a character at a time: under Raku++
#| a second $*IN.get on a pipe returns nothing and .lines reads to the end
#| before answering, and a coach must answer as the person types.
sub read-line(--> Str) {
    my $s = '';
    loop {
        my $c = $*IN.getc;
        without $c { return $s ne '' ?? $s !! Str }
        last if $c eq "\n";
        $s ~= $c;
    }
    $s.subst(/ \r $ /, '');
}

sub tell(Str $line) is export { say pretty($line) }

#| A short block a person can take in at a glance: a title under the icon,
#| a sentence or two, and the one command that comes next.  The shape every
#| human-facing command answers in, so nothing is a wall.
sub calm(Str $title, *@body, :@next, Str :$command) is export {
    my $sc = $command.defined ?? Screen.new(:$command, :context($title)) !! Screen.new(:heading($title));
    $sc.lines(|wrap(@body.join(' '), ANSWER-WIDTH).map({ "  $_" })) if @body;
    $sc.lines(|@next.map({ pretty(sprintf('  iz4 %-14s %s', .key, .value)) })) if @next;
    print $sc.screen;
}

#| A command's answer for a person: its title, then each chunk (a list of
#| lines, or a string of them) with a blank row between, so every command
#| opens the same way and nothing arrives as a wall.
sub answer(Str $command, Str $context, **@chunks) is export {
    my $sc = Screen.new(:$command, :$context);
    for @chunks.grep(*.so) -> $c { $sc.lines(|($c ~~ Str ?? $c.lines !! $c.list)) }
    print $sc.screen;
}

#| The title alone, for a command whose answer arrives in stages (questions,
#| a run of tests): the screen still begins with it.
sub head(Str $command, Str $context = '') is export {
    say Screen.new(:$command, :$context).title-line;
    say '';
}

#| Body text, wrapped and indented under a title.
sub para(*@s --> List) is export { wrap(@s.join(' '), PARAGRAPH-WIDTH).map({ "  $_" }).List }

#| The one next step, with why, as every screen ends.
sub next-line(Str $cmd, Str $why = '' --> Str) is export { pretty("next:  $cmd" ~ ($why ne '' ?? "   ($why)" !! '')) }

#| A note to standard error that a person can read past: dimmed on a terminal.
sub quiet(Str $text) is export { note pretty-on() && $*ERR.t ?? INK-DIM ~ $text ~ INK-OFF !! $text }

#| Show a drafted answer and let the person keep it with Enter or type
#| their own.  The words that go in the file are the ones they chose.
sub keep-or-type(Str $lead, Str $draft, Str $what --> Str) is export {
    say '';
    say $lead;
    say "  $draft";
    my $said = ask("Enter keeps that; or type your own.\n> ");
    user-error("iz4 init needs $what") without $said;
    $said.trim eq '' ?? $draft !! $said.trim;
}

#| Ask until there is an answer, three times at most.
sub ask-required(Str $prompt, Str $what --> Str) is export {
    for ^3 {
        my $answer = (ask($prompt) // user-error(phrase('cli.no-answer', what => $what))).trim;
        return $answer if $answer ne '';
        say phrase('cli.one-plain-sentence');
    }
    user-error(phrase('cli.no-answer', what => $what));
}

#| The numbered next steps that clear what a command found, and the one
#| that confirms it.  A step is a command to run or, where iz4 must not
#| touch a person's words, what to change by hand.
sub say-next(@steps, Str :$then) is export {
    say pretty('next:');
    my $n = 0;
    say "  {++$n}. $_" for @steps;
    say "  then: $then again" with $then;
}

#| A long answer cut to fit one row of a checklist.
sub short(Str $s --> Str) is export { $s.chars > SHORT-TEXT ?? $s.substr(0, SHORT-TEXT - 3).trim-trailing ~ '...' !! $s }

#| 's' unless there is exactly one: "1 test", "2 tests".
sub s-for($n --> Str) is export { $n == 1 ?? '' !! 's' }

#| A count with its noun: "1 test", "3 tests".
sub counted($n, Str $noun --> Str) is export { "$n $noun" ~ s-for($n) }

#| One plain glyph: green tick, red cross, yellow question; coloured only
#| on a terminal that has not asked for no colour.
sub mark(Str $glyph --> Str) is export {
    return $glyph if %*ENV<NO_COLOR> or not $*OUT.t;
    my $ink = do given $glyph { when (DONE-MARK) { INK-TICK }; when (FAILED-MARK) { INK-RED }; default { INK-AMBER } };
    $ink ~ $glyph ~ INK-OFF;
}
