# Copyright Nige Ltd. Author: Nigel Hamilton.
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
use IZ4::Command::Suggest::Words;

sub suggest-command(Str :$file) is export {
    my $path  = try resolve-target($file);
    my $dir   = $path.defined ?? $path.parent !! $*CWD;
    my $reply = try while-waiting(agent-is-looking(agent-short()),
                                  { agent-suggest($dir, current => ($path.defined ?? $path.slurp !! '')) });
    user-error(suggestion-failed($!.message.lines.head)) without $reply;
    head('suggest', A-FEW-CANDIDATES) if pretty-on();
    show-suggestions(%$reply, $path);
    0;
}

#| From init: ask the agent for candidates and go through them.  False
#| when the agent could not be asked, so the caller can coach instead.
sub review-suggestions(IO::Path $path, Bool :$quiet = False --> Bool) is export {
    my $reply = try while-waiting(agent-is-looking(agent-short()),
                                  { agent-suggest($path.parent, current => $path.slurp) });
    without $reply {
        say could-not-ask($!.message.lines.head) if $!.message or not $quiet;
        return False;
    }
    show-suggestions(%$reply, $path);
    True;
}

# ------------------------------------------------------------ a starter pack

sub suggest-saas-command(Bool :$json = False, Bool :$brief = False, Str :$file) is export {
    read-pack(SAAS-ESSENTIALS.list, :word<saas>, :id<saas-essentials>, :name('SaaS Essentials'),
              |PACK-WORDS<saas>, :$json, :$brief, :$file);
}

sub suggest-sovereignty-command(Bool :$json = False, Bool :$brief = False, Str :$file) is export {
    read-pack(HUMAN-SOVEREIGNTY.list, :word<sovereignty>, :id<human-sovereignty>, :name('Human Sovereignty'),
              |PACK-WORDS<sovereignty>, :$json, :$brief, :$file);
}

#| A starter pack, read aloud: ideas to think with.  It only suggests, so it
#| writes nothing, and it needs no IZ4 and no agent.
sub read-pack(@pack, Str :$word!, Str :$id!, Str :$name!, Str :$intro!, Str :$closing!,
              Bool :$json, Bool :$brief, Str :$file --> Int) {
    two-machine-forms() if $json and brief-wanted($brief);
    return pack-as-a-document(@pack, $id) if $json;
    return pack-as-records(@pack)         if brief-wanted($brief);

    my $there-is-an-iz4 = (try resolve-target($file)).defined;
    my $sc = Screen.new(:command("suggest $word"), :context(ideas-to-think-with($name)));
    $sc.lines(|para(none-is-added($intro)));
    $sc.lines("  {.<title>}", |para(when-then($_)), |para(it-protects($_)), |para(.<ask>)) for @pack;
    $sc.lines(|para($closing));
    $sc.lines($there-is-an-iz4
        ?? next-line(add-from($word), TAKE-THE-ONES-THAT-FIT)
        !! next-line('iz4 init', START-AN-IZ4-FIRST));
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
    return say NOTHING-STOOD-OUT if not %found<strong> and not %found<possible>;
    return list-the-candidates(%found, :there-is-an-iz4($path.defined)) if not $path.defined or not interactive();
    go-through-the-candidates(%found, $path);
}

sub say-how-many-were-found(%found) {
    my ($strong, $possible) = %found<found><strong possible>;
    my $left-out = %found<implementation> + %found<not-iz4>;
    say ANALYSED;
    say found-so-many(+$strong, +$possible);
    say showing-the-strongest(+%found<strong>, +%found<possible>) if $strong > %found<strong> or $possible > %found<possible>;
    say left-out(+$left-out, %found<implementation>[0]<text> // %found<not-iz4>[0]<text>) if $left-out;
}

sub long-note-for(Str $text --> Str) { long-note(draft-words($text)) }

#| Nobody is here to answer, or there is no IZ4 to add to: list them.
sub list-the-candidates(%found, Bool :$there-is-an-iz4) {
    for %found<strong>.list -> %candidate {
        say strong-candidate(%candidate<text>);
        say "  {long-note-for(%candidate<text>)}" if too-long(%candidate<text>);
        say it-protects-line(%candidate<because>) if %candidate<because>;
    }
    for %found<possible>.list -> %candidate {
        say possible-candidate(%candidate<text>);
        say "  {long-note-for(%candidate<text>)}" if too-long(%candidate<text>);
        say "  {only-you-can-say(%candidate<question>)}" if %candidate<question>;
    }
    say '';
    say nothing-was-added(:$there-is-an-iz4);
}

#| One at a time, the strongest first; each one the person wants is
#| coached in, so what goes in the file is in their words.
sub go-through-the-candidates(%found, IO::Path $path) {
    say STRONGEST-FIRST;
    my @queue = |%found<strong>.map({ %( |$_, kind => 'strong' ) }),
                |%found<possible>.map({ %( |$_, kind => 'possible' ) });
    my $before = +check-doc($path).invariants;
    my $seen   = 0;
    for @queue -> %candidate {
        say '';
        say candidate-line(%candidate<kind>, %candidate<text>);
        say long-note-for(%candidate<text>) if too-long(%candidate<text>);
        say only-you-can-say(%candidate<question>) if %candidate<question>;
        my $answer = yes-no-or-quit(CONSIDER-IT);
        last if $answer eq 'quit';
        $seen++;
        next if $answer eq 'no';
        coach-into($path, :candidate(%candidate<text>), :suggested-because(%candidate<because>));
    }
    my $added = +check-doc($path).invariants - $before;
    say '';
    say how-it-went($added, $seen - $added, +@queue - $seen);
    say next-line('iz4 test', GIVE-IT-A-TEST) if $added > 0;
}
