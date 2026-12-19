# iz4 suggest: candidate invariants for a person to consider, from an
# agent's reading of the repository or from a starter pack.
unit module IZ4::Command::Suggest;

use IZ4;
use IZ4::Register;
use IZ4::CLI::Help;
use IZ4::Intent::Pack;
use IZ4::CLI::Screen;
use IZ4::Agents::Assist;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Add;

sub suggest-command(Str :$file) is export {
    my $path  = try resolve-target($file);
    my $dir   = $path.defined ?? $path.parent !! $*CWD;
    my $reply = try while-waiting("your agent ({agent-short()}) is looking for candidate invariants",
                                  { agent-suggest($dir, current => ($path.defined ?? $path.slurp !! '')) });
    user-error("agent suggestion failed: {$!.message.lines.head}; nothing was added") without $reply;
    head('suggest', 'a few candidates, for you to decide') if pretty-on();
    show-suggestions(%$reply, $path);
    0;
}

#| From init: ask the agent for candidates and go through them.  False
#| when the agent could not be asked, so the caller can coach instead.
sub review-suggestions(IO::Path $path, Bool :$quiet = False --> Bool) is export {
    my $reply = try while-waiting("your agent ({agent-short()}) is looking for candidate invariants",
                                  { agent-suggest($path.parent, current => $path.slurp) });
    without $reply {
        say "The agent could not be asked ({$!.message.lines.head}), so one question at a time instead." unless $quiet && !$!.message;
        return False;
    }
    show-suggestions(%$reply, $path);
    True;
}

# ------------------------------------------------------------ a starter pack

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

#| A starter pack, read aloud: ideas to think with.  It only suggests, so it
#| writes nothing, and it needs no IZ4 and no agent.
sub read-pack(@pack, Str :$word!, Str :$id!, Str :$name!, Str :$intro!, Str :$closing!,
              Bool :$json, Bool :$brief, Str :$file --> Int) {
    two-machine-forms() if $json && brief-wanted($brief);
    return pack-as-a-document(@pack, $id) if $json;
    return pack-as-records(@pack)         if brief-wanted($brief);

    my $there-is-an-iz4 = (try resolve-target($file)).defined;
    my $sc = Screen.new(:command("suggest $word"), :context("$name, ideas to think with"));
    $sc.lines(|para("$intro None is added for you."));
    $sc.lines("  {.<title>}", |para("When {.<when>}, {.<always>}."), |para("It protects {.<protects>}."), |para(.<ask>)) for @pack;
    $sc.lines(|para($closing));
    $sc.lines($there-is-an-iz4
        ?? next-line("iz4 add from $word", 'lists them by name; take the ones that fit')
        !! next-line('iz4 init', 'start an IZ4, then add the ones that fit'));
    print $sc.screen;
    0;
}

sub pack-as-a-document(@pack, Str $id --> Int) {
    say json-encode(%( schema       => 'iz4-pack/1',
                       pack         => $id,
                       adds_nothing => True,
                       suggestions  => @pack.map({ %$_ }).Array ));
    0;
}

sub pack-as-records(@pack --> Int) {
    say (.<title>, .<when>, .<always>, .<protects>).join("\t") for @pack;
    0;
}

# ------------------------------------------------------------ what an agent found

#| What the agent found, and then the candidates: gone through one at a
#| time where a person is here to answer, and only listed where not.
sub show-suggestions(%found, $path) {
    say-how-many-were-found(%found);
    return say "Nothing stood out as enduring intent. That is a fine answer; 'iz4 add' when something does."
        unless %found<strong> || %found<possible>;
    return list-the-candidates(%found, :there-is-an-iz4($path.defined)) if !$path.defined || !interactive();
    go-through-the-candidates(%found, $path);
}

sub say-how-many-were-found(%found) {
    my ($strong, $possible) = %found<found><strong possible>;
    my $left-out = %found<implementation> + %found<not-iz4>;
    say 'Analysed repository.';
    say "I found $strong strong candidate invariant{s-for($strong)} and $possible "
      ~ "thing{s-for($possible)} that may depend on product intent.";
    say "Showing the strongest {+%found<strong>} and {+%found<possible>}: fewer, stronger invariants beat apparent completeness."
        if $strong > %found<strong> || $possible > %found<possible>;
    say "Left out $left-out as implementation or not IZ4 (for example: {%found<implementation>[0]<text> // %found<not-iz4>[0]<text>})."
        if $left-out;
}

#| Said beside a draft that still runs long, so the person cuts it
#| rather than keeping words nobody will read.
sub long-note(Str $text --> Str) {
    "That is {draft-words($text)} words, which is long to read before every change. Say it shorter if you keep it.";
}

#| Nobody is here to answer, or there is no IZ4 to add to: list them.
sub list-the-candidates(%found, Bool :$there-is-an-iz4) {
    for %found<strong>.list -> %candidate {
        say "\nStrong candidate: {%candidate<text>}";
        say "  {long-note(%candidate<text>)}" if too-long(%candidate<text>);
        say "  PROTECTS: {%candidate<because>}" if %candidate<because>;
    }
    for %found<possible>.list -> %candidate {
        say "\nPossible, needs your intent: {%candidate<text>}";
        say "  {long-note(%candidate<text>)}" if too-long(%candidate<text>);
        say "  Only you can say: {%candidate<question>}" if %candidate<question>;
    }
    say '';
    say $there-is-an-iz4
        ?? "Nothing was added. Review them on a terminal with 'iz4 suggest', or add one with 'iz4 add'."
        !! "Nothing was added. Run 'iz4 init' first, then 'iz4 suggest' again.";
}

#| One at a time, the strongest first; each one the person wants is
#| coached in, so what goes in the file is in their words.
sub go-through-the-candidates(%found, IO::Path $path) {
    say "Let's review the strongest one first.";
    my @queue = |%found<strong>.map({ %( |$_, kind => 'strong' ) }),
                |%found<possible>.map({ %( |$_, kind => 'possible' ) });
    my $before = +check-doc($path).invariants;
    my $seen   = 0;
    for @queue -> %candidate {
        say '';
        say %candidate<kind> eq 'strong' ?? "Candidate: {%candidate<text>}" !! "Possible: {%candidate<text>}";
        say long-note(%candidate<text>) if too-long(%candidate<text>);
        say "Only you can say: {%candidate<question>}" if %candidate<question>;
        my $answer = yes-no-or-quit('Consider it?');
        last if $answer eq 'quit';
        $seen++;
        next if $answer eq 'no';
        coach-into($path, :candidate(%candidate<text>), :suggested-because(%candidate<because>));
    }
    my $added = +check-doc($path).invariants - $before;
    say '';
    say "Added $added, left out {$seen - $added}, not reached {+@queue - $seen}. What went in is in your words.";
    say next-line('iz4 test', 'give what you added its test') if $added > 0;
}
