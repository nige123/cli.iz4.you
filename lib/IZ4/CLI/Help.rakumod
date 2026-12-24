# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::CLI::Help;
use IZ4::Settings;
use IZ4::CLI::Help::Words;
use IZ4::Words;

#| Help a person can hold in their head.
#|
#| 'iz4 help' shows the handful of commands for everyday work and the
#| few for when intent changes, and stops.  Everything else is one step
#| away: 'iz4 help more' lists the rest in small groups, and 'iz4 help
#| <command>' says what one command is for, how to call it, and gives
#| one example.  No screen here is long, on purpose: a person reading
#| help is in the middle of something else.
#|
#| An action is a word, never a flag: 'iz4 foundation restore', 'iz4
#| test list'.  Flags only adjust how a command does its one thing.

#| Every command, in the order it is listed: the topics live with the
#| help's other words, in lib/IZ4/CLI/Help/Words.rakumod.
sub topics(--> List) is export { help-topics() }

#| A shell completion script, made from the help topics so it always
#| matches the commands: the first word, the words that follow it, and the
#| flags its help shows.  It only prints; nothing is installed or run.
sub completion-script(Str $shell --> Str) is export {
    my @first   = topics().map(*.name.words[0]).unique;
    my %summary = topics().grep({ .name.words == 1 }).map({ .name => .summary });
    my %after   = words-after-each-command(@first);
    given $shell {
        when 'bash' { bash-completion(@first, %after) }
        when 'zsh'  { zsh-completion(@first, %summary, %after) }
        when 'fish' { fish-completion(@first, %summary, %after) }
    }
}

#| What can follow each first word: its second words, and the flags its
#| help shows.
sub words-after-each-command(@first --> Hash) {
    my %after;
    for topics() -> $topic {
        my @words = $topic.name.words;
        %after{@words[0]}.push: @words[1] if @words > 1;
        %after{@words[0]}.append: $topic.usage.join(' ').comb(/ '--' <[a..z]> <[a..z\-]>* /);
    }
    %after{$_} = (%after{$_} // ()).unique.List for @first;
    %after;
}

sub bash-completion(@first, %after --> Str) {
    my @lines = '# iz4 completion for bash: source <(iz4 completion bash)', '_iz4() {',
                '    local cur=${COMP_WORDS[COMP_CWORD]}',
                "    if [ \$COMP_CWORD -eq 1 ]; then COMPREPLY=(\$(compgen -W \"{@first.join(' ')}\" -- \"\$cur\")); return; fi",
                '    case "${COMP_WORDS[1]}" in';
    @lines.push: "        $_) COMPREPLY=(\$(compgen -W \"{%after{$_}.join(' ')}\" -- \"\$cur\"));;" for @first.grep({ %after{$_} });
    @lines.append: '    esac', '}', 'complete -F _iz4 iz4';
    @lines.join("\n") ~ "\n";
}

sub zsh-completion(@first, %summary, %after --> Str) {
    my sub quoted(Str $s) { $s.subst(':', '\:', :g).subst("'", "'\\''", :g) }
    my @lines = '#compdef iz4', '# iz4 completion for zsh: save as _iz4 on your fpath', '_iz4() {',
                '    local -a commands', '    commands=(';
    @lines.push: "        '{quoted($_)}:{quoted(%summary{$_} // '')}'" for @first;
    @lines.append: '    )', '    if (( CURRENT == 2 )); then _describe -t commands "iz4 command" commands; return; fi',
                   '    case $words[2] in';
    @lines.push: "        $_) compadd -- {%after{$_}.join(' ')};;" for @first.grep({ %after{$_} });
    @lines.append: '    esac', '}', 'compdef _iz4 iz4';
    @lines.join("\n") ~ "\n";
}

sub fish-completion(@first, %summary, %after --> Str) {
    my sub quoted(Str $s) { $s.subst("'", "\\'", :g) }
    my @lines = '# iz4 completion for fish: save as ~/.config/fish/completions/iz4.fish', 'complete -c iz4 -f';
    @lines.push: "complete -c iz4 -n __fish_use_subcommand -a $_ -d '{quoted(%summary{$_} // '')}'" for @first;
    for @first.grep({ %after{$_} }) -> $command {
        @lines.push: fish-line($command, $_) for %after{$command}.list;
    }
    @lines.join("\n") ~ "\n";
}

#| A flag is offered as a long option, a word as an argument.
sub fish-line($command, $word --> Str) {
    $word.starts-with('--')
        ?? "complete -c iz4 -n '__fish_seen_subcommand_from $command' -l {$word.substr(2)}"
        !! "complete -c iz4 -n '__fish_seen_subcommand_from $command' -a $word";
}

sub topic(Str $name --> Topic) is export { topics().first({ .name eq $name }) // Topic }

#| The first screen: what iz4 is, the commands for everyday work, the
#| few for when intent changes, and where the rest is.  Nothing more.
#| Windows Terminal is UTF-8 without saying so in LANG.
my sub utf8-terminal(--> Bool) { so ((%*ENV<LC_ALL> // %*ENV<LC_CTYPE> // %*ENV<LANG> // '') ~~ /:i 'utf' '-'? '8'/) || (%*ENV<WT_SESSION> // '') ne '' }

#| The mark in text, one line: the icon, then the name and what it is for.
#| A line of air above and below, so the first screen opens calmly.
sub text-logo(--> List) is export {
    (phrase('help.the-logo-line', mark => diamond()),);
}

sub help-index(--> Str) is export {
    my @l = '', |text-logo(), '';
    for (phrase('help.every-day'), phrase('help.change')) -> $g {
        @l.push: $g;
        @l.push: sprintf('  iz4 %-10s %s', .name, .summary) for topics().grep({ .group eq $g });
        @l.push: '';
    }
    @l.push: phrase('help.more-on-one-command');
    @l.push: phrase('help.the-rest');
    @l.push: '';
    @l.join("\n") ~ "\n";
}

#| Everything not on the first screen, in small groups.  The commands a
#| tool calls are left to 'iz4 help machine'.
sub help-more(--> Str) is export {
    my @l = '', phrase('help.help-more-title', mark => diamond()), '';
    for topics().map(*.group).unique.grep({ $_ ne phrase('help.every-day') && $_ ne phrase('help.change') && $_ ne 'For tools' }) -> $g {
        @l.push: $g;
        @l.push: sprintf('  iz4 %-14s %s', .name, .summary) for topics().grep({ .group eq $g });
        @l.push: '';
    }
    @l.push: phrase('help.more-on-one-command');
    @l.push: phrase('help.the-tools-call');
    @l.push: '';
    @l.push: phrase('help.highlights');
    @l.push: '';
    @l.join("\n") ~ "\n";
}

sub help-machine(--> Str) is export {
    my @l = '', phrase('help.help-machine-title', mark => diamond()), '';
    @l.push: sprintf('  iz4 %-14s %s', .name, .summary) for topics().grep({ .group eq 'For tools' });
    @l.append: the-machine-contract();
    @l.join("\n") ~ "\n";
}

sub wrap-at(Str $text, Int $width --> List) {
    my @lines; my $line = '';
    for $text.words -> $w {
        if $line eq '' { $line = $w }
        elsif $line.chars + 1 + $w.chars <= $width { $line ~= ' ' ~ $w }
        else { @lines.push($line); $line = $w }
    }
    @lines.push($line) if $line ne '';
    @lines.List;
}

#| One command: what it is for, how to call it, a little more, one example.
sub help-topic(Topic $t --> Str) is export {
    my @l = '', "{diamond()} iz4 {$t.name}: {$t.summary}", '';
    @l.push: "  $_" for $t.usage;
    if $t.more ne '' { @l.push: ''; @l.append: wrap-at($t.more, HELP-WIDTH) }
    if $t.example ne '' { @l.push: '', phrase('help.for-example'), "  {$t.example}" }
    @l.push: '';
    @l.join("\n") ~ "\n";
}

#| Help for what was asked: nothing (the first screen), 'more', 'machine',
#| a command, or a word that begins some commands.  Returns the text and
#| whether the request was understood.
# How many letters apart two words are: a slip of the fingers is one or two.
sub distance(Str $a, Str $b --> Int) {
    my @row = 0 .. $b.chars;
    @row = row-below(@row, $_, $a.substr($_ - 1, 1), $b) for 1 .. $a.chars;
    @row[*-1];
}

#| One more letter of the first word: how far each beginning of the second
#| is from it, from the row above.
sub row-below(@above, Int $i, Str $letter, Str $b --> List) {
    my @row = $i;
    for 1 .. $b.chars -> $j {
        my $cost = $letter eq $b.substr($j - 1, 1) ?? 0 !! 1;
        @row.push: min(@above[$j] + 1, @row[$j - 1] + 1, @above[$j - 1] + $cost);
    }
    @row.List;
}

# ------------------------------------------------------------ pretty

#| Whether to dress output for a person: only on a terminal, never into a
#| pipe, a file or a test, so what a tool reads is byte for byte what it
#| always was.  NO_COLOR and TERM=dumb turn it off; IZ4_COLOR=1 or 0 says
#| outright.
sub pretty-on(--> Bool) is export {
    return %*ENV<IZ4_COLOR> eq '1' if (%*ENV<IZ4_COLOR> // '') eq any('0', '1');
    return False if (%*ENV<NO_COLOR> // '') ne '' or (%*ENV<TERM> // '') eq 'dumb';
    so $*OUT.t;
}


#| The brand's green, as this terminal can show it; ink stays the terminal's own.
my sub green(--> Str) { (%*ENV<COLORTERM> // '') eq 'truecolor' | '24bit' ?? INK-GREEN !! INK-GREEN-NEAREST }

#| The icon that marks an invariant: a diamond holding a diamond, the
#| brand's mark in one character.
sub diamond(--> Str) is export { utf8-terminal() ?? BRAND-MARK !! BRAND-MARK-PLAIN }

#| Before a name, one of four marks says what is known of the invariant.
#| Each is a different shape, so it reads without colour, and each has a
#| plain twin for a terminal that cannot draw it:
#|   held      ◆ (*)  a test names it and passed; the foundation, word for word
#|   promised  ◇ (o)  in the IZ4 and settled; nothing yet shows it holds
#|   broken    ✕ (x)  a test names it and fails
#|   unknown   ? (?)  it could not be checked: no run, no runner, a timeout
#| The command sets the map from the evidence before it prints.  A name
#| the map does not know keeps the icon: this command assessed nothing.
my %SOLID;
sub mark-solid(%solid) is export { %SOLID = %solid }
#| The state behind a name: held, promised, broken, unknown, or '' when the
#| map does not know it.  True and False still mean held and promised.
sub mark-state(Str $name --> Str) is export {
    return '' unless %SOLID;
    return '' unless (%SOLID{$name}:exists);
    my $v = %SOLID{$name};
    $v ~~ Bool ?? ($v ?? 'held' !! 'promised') !! ~$v;
}
sub mark-for(Str $name --> Str) is export {
    my $s = mark-state($name);
    return diamond() unless $s;
    STATE-MARKS{$s}[utf8-terminal() ?? 0 !! 1];
}
#| The mark with its colour, for a line a command builds itself: green when
#| held, red when broken, plain otherwise; plain throughout when colour is off.
sub mark-shown(Str $name, Bool :$on = pretty-on() --> Str) is export {
    my $m = mark-for($name);
    return $m unless $on;
    given mark-state($name) { when 'held' | '' { green() ~ $m ~ INK-OFF }; when 'broken' { INK-RED ~ $m ~ INK-OFF }; default { $m } }
}
#| The marks and what each means, one line, as this terminal draws them.
sub marks-legend(--> Str) is export {
    my $i = utf8-terminal() ?? 0 !! 1;
    phrase('help.the-marks-legend', held => STATE-MARKS<held>[$i], promised => STATE-MARKS<promised>[$i], broken => STATE-MARKS<broken>[$i], unknown => STATE-MARKS<unknown>[$i]);
}

#| Text as a person sees it on a terminal: a promise's name under a
#| green diamond, the field labels and the two questions in bold,
#| comments dimmed, ticks green and crosses red.  Nothing is added or
#| removed but colour, and the diamond that stands in for PROMISE or
#| FOUNDATION.  With :!on the text comes back
#| untouched.  Within a line: a promise's name (a dotted name with a
#| letter first and two dots or more, so a version or a file is not one)
#| and the keywords, in bold.
my sub emphasise(Str $s --> Str) {
    $s.subst(/ <!after <[\w / : . \-]>> (<[a..z]> <[a..z 0..9 \-]>* ['.' <[a..z 0..9 \-]>+] ** 2..*) <!before <[\w /]>> /, { "{INK-BOLD}{$0}{INK-OFF}" }, :g)
      .subst(/ <!after \w> ('IS FOR WHAT' '?'? | 'IS FOR WHO' '?'? | 'INVARIANT' | 'PROMISE' | 'FOUNDATION' | 'WHEN' | 'ALWAYS' | 'PROTECTS' | 'CHANGES REQUIRE' | 'CHECKED WITH') <!before \w> /, { "{INK-BOLD}{$0}{INK-OFF}" }, :g)
}

sub pretty(Str $text, Bool :$on = pretty-on() --> Str) is export {
    return $text unless $on;
    my $green = green();
    $text.lines(:!chomp).map(-> $line {
        dressed($line.chomp, $green) ~ ($line.ends-with("\n") ?? "\n" !! '')
    }).join;
}

#| One line, dressed by what it begins with.  The first kind that fits
#| decides, so the order below matters.
my sub dressed(Str $l, Str $green --> Str) {
    # the lines that open a section, before a heading could be taken for one
    return "{INK-BOLD}{$0}:{INK-OFF}{emphasise(~$1)}"
        if $l ~~ / ^ ('outcome' | 'next' | 'gate' | 'commitments and protections' | 'checks' | 'touches' | 'approval' | 'checked' | 'All held') ':' (.*) $ /;
    # the gate's proposal lines, which lead with PROMISE and go on in the same line
    return "{$0}{mark-shown(~$2, :on)} {INK-BOLD}{$2}{INK-OFF}{emphasise(~$3)}" if $l ~~ / ^ (\h*) ('PROMISE') ' ' (\S+) (.*) $ /;
    # a card's heading: the mark stands in for PROMISE or FOUNDATION
    return "{mark-shown(~$1, :on)} {INK-BOLD}{$1}{INK-OFF}{$2}" if $l ~~ / ^ ('PROMISE' | 'FOUNDATION') ' ' (\S+) (\h*) $ /;
    # the field labels, wherever they lead a line, and the two questions
    return "{$0}{INK-BOLD}{$1}{INK-OFF}{$2}{$3}"
        if $l ~~ / ^ (\h*) ('CHANGES REQUIRE' | 'CHECKED WITH' | 'WHEN' | 'ALWAYS' | 'PROTECTS') (':' | ' before:' | ' after:' | \h | $) (.*) $ /;
    return "{INK-BOLD}{$0}{INK-OFF}{$1}" if $l ~~ / ^ ('IS FOR WHAT?' | 'IS FOR WHO?') (.*) $ /;
    # comments, dimmed; the rule-off too
    return "{INK-DIM}{$l}{INK-OFF}" if $l ~~ / ^ '#' /;
    # the check's marks, and the gate's
    return "{$0}{$green}✓{INK-OFF}{emphasise(~$1)}"   if $l ~~ / ^ (\h*) '✓' (.*) $ /;
    return "{$0}{INK-RED}✗{INK-OFF}{emphasise(~$1)}"      if $l ~~ / ^ (\h*) '✗' (.*) $ /;
    return "{$0}{INK-AMBER}?{INK-OFF} {emphasise(~$1)}"   if $l ~~ / ^ (\h*) '?' ' ' (.*) $ /;
    # verdicts
    return "{INK-BOLD}{$l}{INK-OFF}" if $l ~~ / ^ ('OK ' | 'NOT YET ') /;
    # every header: the icon, then 'iz4', the command and the colon in bold
    return "{$green}{$0}{INK-OFF}{INK-BOLD}{$1}{INK-OFF}{emphasise(~$2)}" if $l ~~ / ^ (['◈' | '*']) (' iz4' [' ' <-[:\s]>+]* ':') (.*) $ /;
    # a block's title: the icon, then bold words
    return "{$green}{$0}{INK-OFF} {INK-BOLD}{$1}{INK-OFF}" if $l ~~ / ^ ('◈') ' ' (.*) $ /;
    # the help's commands, and the text logo's green centre
    return "{INK-BOLD}{$0}{INK-OFF}{$1}" if $l ~~ / ^ ('  iz4' [ ' ' <-[\h]>+ ]+?) (\h ** 2..* .*) $ /;
    return "{INK-BOLD}{$0}{INK-OFF}{$1}" if $l ~~ / ^ ('  iz4 ' \S+) (.*) $ /;
    emphasise($l);
}

sub help-for(@words, Bool :$command = False --> List) is export {
    my $asked = @words.join(' ').trim.lc;
    return (help-index(), True) if $asked eq '';
    return (help-more(), True) if $asked eq 'more' | 'all';
    return (help-machine(), True) if $asked eq 'machine' | 'tools';
    # a command that has gone: say what took its place
    $asked = 'protects' if $asked eq 'because';
    with topic($asked) { return (help-topic($_), True) }
    # 'iz4 help gate install': the action is part of the command it belongs to
    my @w = $asked.words;
    for (1 ..^ @w.elems).reverse -> $n {
        with topic(@w.head($n).join(' ')) { return (help-topic($_), True) }
    }
    # 'check' is two commands for tools as well as one for people: show the one asked for, then name the others
    my @under = topics().grep({ .name.starts-with("$asked ") });
    if @under {
        my @l = phrase('help.has-more-than-one-form', asked => $asked), '';
        @l.push: sprintf('  iz4 %-14s %s', .name, .summary) for @under;
        return (@l.join("\n") ~ "\n", True);
    }
    my @near = topics().grep({ .name.contains($asked) || $asked.contains(.name.words[0])
                               || distance($asked, .name) <= TYPO-DISTANCE }).head(NEAR-COMMANDS-SHOWN);
    # a mistyped command is offered the command; a mistyped 'iz4 help X' the help
    my $hint = @near ?? did-you-mean(@near.map({ ($command ?? 'iz4 ' !! 'iz4 help ') ~ .name })) !! '';
    # a command that took a new word: one line, with the word it has now
    return (phrase('help.update-is-now'), False) if $asked eq 'update' | 'update check';
    # the commands that moved a file between forms went with those forms
    return (phrase('help.no-more-migrate'), False) if $asked eq 'migrate';
    # one thing to read, not the whole list again
    (phrase('help.no-such-command', asked => $asked, hint => $hint), False);
}
