# iz4 suggest: candidate invariants for a person to consider, from an
# agent's reading of the repository or from a starter pack.
unit module IZ4::Command::Suggest;

use IZ4;
use IZ4::Register;
use IZ4::Help;
use IZ4::Pack;
use IZ4::Screen;
use IZ4::Assist;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Add;

sub suggest-command(Str :$file) is export {
    my $path = try resolve-target($file);
    my $dir  = $path.defined ?? $path.parent !! $*CWD;
    my $reply = try while-waiting("your agent ({agent-short()}) is looking for candidate invariants", { agent-suggest($dir, current => ($path.defined ?? $path.slurp !! '')) });
    user-error("agent suggestion failed: {$!.message.lines.head}; nothing was added") without $reply;
    head('suggest', 'a few candidates, for you to decide') if pretty-on();
    show-suggestions(%$reply, $path);
    0;
}

#| A starter pack, read aloud: ideas to think with.  It only suggests, so it
#| writes nothing, and it needs no IZ4 and no agent.
sub read-pack(@pack, Str :$word!, Str :$id!, Str :$name!, Str :$intro!, Str :$closing!,
              Bool :$json, Bool :$brief, Str :$file --> Int) {
    two-machine-forms() if $json && brief-wanted($brief);
    if $json {
        say json-encode(%( schema => 'iz4-pack/1', pack => $id, adds_nothing => True,
                           suggestions => @pack.map({ %$_ }).Array ));
        return 0;
    }
    if brief-wanted($brief) {
        say (.<title>, .<when>, .<always>, .<protects>).join("\t") for @pack;
        return 0;
    }
    my $path = try resolve-target($file);
    my @chunks = para("$intro None is added for you."),
                 |@pack.map({ ("  {.<title>}", |para("When {.<when>}, {.<always>}."), |para("It protects {.<protects>}."), |para(.<ask>)).List }),
                 para($closing),
                 ($path.defined ?? next-line("iz4 add from $word", 'lists them by name; take the ones that fit')
                                !! next-line('iz4 init', 'start an IZ4, then add the ones that fit'));
    my $sc = Screen.new(:command("suggest $word"), :context("$name, ideas to think with"));
    for @chunks -> $c { $sc.lines(|($c ~~ Str ?? $c.lines !! $c.list)) }
    print $sc.screen;
    0;
}

sub suggest-saas-command(Bool :$json = False, Bool :$brief = False, Str :$file) is export {
    read-pack(SAAS-ESSENTIALS.list, :word<saas>, :id<saas-essentials>, :name('SaaS Essentials'),
              :intro('Seven promises most software people pay for should keep.'),
              :closing('A promise you keep is worth more than seven you copied.'), :$json, :$brief, :$file);
}

sub suggest-sovereignty-command(Bool :$json = False, Bool :$brief = False, Str :$file) is export {
    read-pack(HUMAN-SOVEREIGNTY.list, :word<sovereignty>, :id<human-sovereignty>, :name('Human Sovereignty'),
              :intro('Four promises for software that puts agents to work for people.'),
              :closing('A promise you keep is worth more than four you copied.'), :$json, :$brief, :$file);
}

#| From init: ask the agent for candidates and go through them.  False
#| when the agent could not be asked, so the caller can coach instead.
sub review-suggestions(IO::Path $path, Bool :$quiet = False --> Bool) is export {
    my $reply = try while-waiting("your agent ({agent-short()}) is looking for candidate invariants", { agent-suggest($path.parent, current => $path.slurp) });
    without $reply {
        say "The agent could not be asked ({$!.message.lines.head}), so one question at a time instead." unless $quiet && !$!.message;
        return False;
    }
    show-suggestions(%$reply, $path);
    True;
}

#| Said beside a draft that still runs long, so the person cuts it
#| rather than keeping words nobody will read.
sub long-note(Str $text --> Str) {
    "That is {draft-words($text)} words, which is long to read before every change. Say it shorter if you keep it.";
}

sub show-suggestions(%s, $path) {
        my ($strong, $possible) = %s<found><strong possible>;
        my $left = %s<implementation> + %s<not-iz4>;
        say 'Analysed repository.';
        say "I found $strong strong candidate invariant{$strong == 1 ?? '' !! 's'} and $possible "
          ~ "thing{$possible == 1 ?? '' !! 's'} that may depend on product intent.";
        if $strong > %s<strong> || $possible > %s<possible> {
            say "Showing the strongest {+%s<strong>} and {+%s<possible>}: fewer, stronger invariants beat apparent completeness.";
        }
        say "Left out $left as implementation or not IZ4 (for example: {%s<implementation>[0]<text> // %s<not-iz4>[0]<text>})." if $left;
        unless %s<strong> || %s<possible> {
            say "Nothing stood out as enduring intent. That is a fine answer; 'iz4 add' when something does.";
            return;
        }

        if !$path.defined || !interactive() {
            for %s<strong>.list -> %c {
                say "\nStrong candidate: {%c<text>}";
                say "  {long-note(%c<text>)}" if too-long(%c<text>);
                say "  PROTECTS: {%c<because>}" if %c<because>;
            }
            for %s<possible>.list -> %c {
                say "\nPossible, needs your intent: {%c<text>}";
                say "  {long-note(%c<text>)}" if too-long(%c<text>);
                say "  Only you can say: {%c<question>}" if %c<question>;
            }
            say '';
            say $path.defined
                ?? "Nothing was added. Review them on a terminal with 'iz4 suggest', or add one with 'iz4 add'."
                !! "Nothing was added. Run 'iz4 init' first, then 'iz4 suggest' again.";
            return;
        }

        say "Let's review the strongest one first.";
        my @queue = |%s<strong>.map({ %( |$_, kind => 'strong' ) }),
                    |%s<possible>.map({ %( |$_, kind => 'possible' ) });
        my $before = +check-doc($path).invariants;
        my $seen = 0;
        for @queue -> %c {
            say '';
            say %c<kind> eq 'strong' ?? "Candidate: {%c<text>}" !! "Possible: {%c<text>}";
            say long-note(%c<text>) if too-long(%c<text>);
            say "Only you can say: {%c<question>}" if %c<question>;
            my $answer = (ask('Consider it? [Y/n/q] ') // 'q').trim.lc;
            last if $answer.starts-with('q');
            $seen++;
            next if $answer.starts-with('n');
            coach-into($path, :candidate(%c<text>), :suggested-because(%c<because>));
        }
        my $added = +check-doc($path).invariants - $before;
        say '';
        say "Added $added, left out {$seen - $added}, not reached {+@queue - $seen}. What went in is in your words.";
        say next-line('iz4 test', 'give what you added its test') if $added > 0;
}
