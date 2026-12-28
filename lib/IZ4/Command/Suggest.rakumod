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
use IZ4::Command::Suggest::Draft;
use IZ4::Command::Add::Words;
use IZ4::Intent::Coach;
use IZ4::CLI::Editor;
use IZ4::CLI::Naming;
use IZ4::Settings;
use IZ4::Words;

sub suggest-command(Str :$file) is export {
    my $path  = try resolve-target($file);
    my $dir   = $path.defined ?? $path.parent !! $*CWD;
    my $reply = try while-waiting(phrase('suggest.agent-is-looking', agent => agent-short()),
                                  { agent-suggest($dir, current => ($path.defined ?? $path.slurp !! '')) });
    user-error(phrase('suggest.suggestion-failed', why => $!.message.lines.head)) without $reply;
    head('suggest', phrase('suggest.a-few-candidates')) if pretty-on();
    show-suggestions(%$reply, $path);
    0;
}

#| From init: ask the agent for candidates and go through them.  False
#| when the agent could not be asked, so the caller can coach instead.
sub review-suggestions(IO::Path $path, Bool :$quiet = False --> Bool) is export {
    my $reply = try while-waiting(phrase('suggest.agent-is-looking', agent => agent-short()),
                                  { agent-suggest($path.parent, current => $path.slurp) });
    without $reply {
        say phrase('suggest.could-not-ask', why => $!.message.lines.head) if $!.message or not $quiet;
        return False;
    }
    show-suggestions(%$reply, $path);
    True;
}

# ------------------------------------------------------------ a starter pack

sub suggest-saas-command(Bool :$json = False, Bool :$brief = False, Str :$file) is export {
    read-pack(SAAS-ESSENTIALS.list, :word<saas>, :id<saas-essentials>, :name('SaaS Essentials'),
              |pack-words()<saas>, :$json, :$brief, :$file);
}

sub suggest-sovereignty-command(Bool :$json = False, Bool :$brief = False, Str :$file) is export {
    read-pack(HUMAN-SOVEREIGNTY.list, :word<sovereignty>, :id<human-sovereignty>, :name('Human Sovereignty'),
              |pack-words()<sovereignty>, :$json, :$brief, :$file);
}

#| A starter pack, read aloud: ideas to think with.  It only suggests, so it
#| writes nothing, and it needs no IZ4 and no agent.
sub read-pack(@pack, Str :$word!, Str :$id!, Str :$name!, Str :$intro!, Str :$closing!,
              Bool :$json, Bool :$brief, Str :$file --> Int) {
    two-machine-forms() if $json and brief-wanted($brief);
    return pack-as-a-document(@pack, $id) if $json;
    return pack-as-records(@pack)         if brief-wanted($brief);

    my $there-is-an-iz4 = (try resolve-target($file)).defined;
    my $sc = Screen.new(:command("suggest $word"), :context(phrase('suggest.ideas-to-think-with', name => $name)));
    $sc.lines(|para(phrase('suggest.none-is-added', intro => $intro)));
    $sc.lines("  {.<title>}", |para(when-then($_)), |para(it-protects($_)), |para(.<ask>)) for @pack;
    $sc.lines(|para($closing));
    $sc.lines($there-is-an-iz4
        ?? next-line(phrase('suggest.add-from', word => $word), phrase('suggest.take-the-ones-that-fit'))
        !! next-line('iz4 init', phrase('suggest.start-an-iz4-first')));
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
    return say phrase('suggest.nothing-stood-out') if not %found<strong> and not %found<possible>;
    return list-the-candidates(%found, :there-is-an-iz4($path.defined)) if not $path.defined or not interactive();
    go-through-the-candidates(%found, $path);
}

sub say-how-many-were-found(%found) {
    my ($strong, $possible) = %found<found><strong possible>;
    my $left-out = %found<implementation> + %found<not-iz4>;
    say phrase('suggest.analysed');
    say found-so-many(+$strong, +$possible);
    say phrase('suggest.showing-the-strongest', strong => +%found<strong>, possible => +%found<possible>) if $strong > %found<strong> or $possible > %found<possible>;
    say left-out(+$left-out, %found<implementation>[0]<text> // %found<not-iz4>[0]<text>) if $left-out;
}

sub long-note-for(Str $text --> Str) { phrase('suggest.long-note', words => draft-words($text)) }

#| Nobody is here to answer, or there is no IZ4 to add to: list them.
sub list-the-candidates(%found, Bool :$there-is-an-iz4) {
    for %found<strong>.list -> %candidate {
        say phrase('suggest.strong-candidate', text => %candidate<text>);
        say "  {long-note-for(%candidate<text>)}" if too-long(%candidate<text>);
        say phrase('suggest.it-applies-when-line', when => %candidate<when>) if %candidate<when>;
        say phrase('suggest.it-protects-line', protects => %candidate<protects>) if %candidate<protects>;
    }
    for %found<possible>.list -> %candidate {
        say phrase('suggest.possible-candidate', text => %candidate<text>);
        say "  {long-note-for(%candidate<text>)}" if too-long(%candidate<text>);
        say "  {only-you-can-say(%candidate<question>)}" if %candidate<question>;
    }
    say '';
    say nothing-was-added(:$there-is-an-iz4);
}

#| One at a time, the strongest first.  Each comes whole, as the agent
#| drafted it, and the person adds it, edits it in their editor, or leaves
#| it.  Nothing is added without their word.
sub go-through-the-candidates(%found, IO::Path $path) {
    say phrase('suggest.strongest-first');
    my @queue = |%found<strong>.map({ %( |$_, kind => 'strong' ) }),
                |%found<possible>.map({ %( |$_, kind => 'possible' ) });
    my ($added, $seen) = 0, 0;
    for @queue.kv -> $i, %candidate {
        my $outcome = review-the-draft($path, %candidate, at => $i + 1, of => +@queue);
        last if $outcome eq 'quit';
        $seen++;
        $added++ if $outcome eq 'added';
    }
    say '';
    say how-it-went($added, $seen - $added, +@queue - $seen);
    say next-line('iz4 test', phrase('suggest.give-it-a-test')) if $added > 0;
}

#| One draft, shown whole, then the person's choice until they add it,
#| leave it or stop: 'added', 'left' or 'quit'.
sub review-the-draft(IO::Path $path, %candidate, Int :$at!, Int :$of! --> Str) {
    my $draft = Draft.from-candidate(%candidate);
    show-the-draft($path, $draft, %candidate, :$at, :$of);
    loop {
        given what-to-do-with-it() {
            when 'add'  { return 'added' if added-the-draft($path, $draft) }
            when 'no'   { return 'left' }
            when 'quit' { return 'quit' }
            when 'edit' { $draft = edited($path, $draft, %candidate, :$at, :$of) }
        }
    }
}

#| The draft after the person has had it in their editor, shown again.
sub edited(IO::Path $path, Draft $draft, %candidate, Int :$at!, Int :$of! --> Draft) {
    my $saved = $draft.from-text(edit-in-the-editor($draft.as-text));
    show-the-draft($path, $saved, %candidate, :$at, :$of);
    $saved;
}

#| The draft as a card: its heading, each field under the card's word for
#| it, and anything the person should know before they decide.
sub show-the-draft(IO::Path $path, Draft $draft, %candidate, Int :$at!, Int :$of!) {
    say '';
    say draft-heading(%candidate<kind>, $at, $of);
    say '';
    my $domain = project-namespace($path) // '';
    for DRAFT-FIELDS.list -> $heading {
        my $value = $heading eq 'NAME' ?? name-to-show($draft.name, $domain) !! $draft.field($heading);
        say field-lines($heading, $value || phrase('suggest.draft-empty'));
    }
    say '';
    my @notes = notes-on($draft, %candidate);
    return unless @notes;
    .say for @notes;
    say '';
}

#| What the person is told beside a draft: the owner's question, a draft
#| that runs long, a field still empty, and what the coach would say.
sub notes-on(Draft $draft, %candidate --> List) {
    my @notes;
    @notes.push: only-you-can-say(%candidate<question>) if %candidate<question>;
    @notes.push: long-note-for($draft.always) if too-long($draft.always);
    @notes.push: phrase('suggest.draft-needs', fields => $draft.what-is-missing.join(', ')) unless $draft.is-whole;
    with coach-note-on($draft.always) { @notes.push: $_ }
    @notes.map({ "  $_" }).List;
}

#| The coach's doubt about the words, as a note: the owner still decides.
sub coach-note-on(Str $always --> Str) {
    return Str if $always eq '';
    my %assessed = assess-candidate($always);
    my $why = not-an-invariant(%assessed<kind> // '', %assessed<signal>) // return Str;
    phrase('suggest.coach-doubts', why => $why);
}

sub name-to-show(Str $name, Str $domain --> Str) {
    return '' if $name eq '';
    return $name if $name.contains('.') or $domain eq '';
    "$name.$domain";
}

#| One field of the card, its words wrapped under its value.
sub field-lines(Str $heading, Str $value --> Str) {
    my @lines = wrap($value, PARAGRAPH-WIDTH - 12);
    my $first = sprintf('  %-10s%s', $heading, @lines.shift // '');
    ($first, |@lines.map({ ' ' x 12 ~ $_ })).join("\n");
}

#| The person's choice for a draft.  Enter alone asks again, since adding
#| takes their word; no answer at all stops, as a closed terminal should.
sub what-to-do-with-it(--> Str) {
    for ^3 {
        my $answer = (ask(phrase('suggest.what-now')) // 'q').trim.lc;
        given $answer.substr(0, 1) {
            when 'a' | 'y' { return 'add'  }
            when 'e'       { return 'edit' }
            when 'n' | 's' { return 'no'   }
            when 'q'       { return 'quit' }
        }
        say phrase('suggest.choose-a-letter');
    }
    'no';
}

#| Add the draft as it stands.  False, with the reason said, when it
#| cannot go in yet, so the person can edit it or leave it.
sub added-the-draft(IO::Path $path, Draft $draft --> Bool) {
    unless $draft.is-whole {
        say phrase('suggest.draft-needs', fields => $draft.what-is-missing.join(', '));
        return False;
    }
    my $id = try add-the-draft($path, $draft);
    return True with $id;
    say phrase('suggest.not-added-yet', why => $!.message.lines.head);
    False;
}

sub add-the-draft(IO::Path $path, Draft $draft --> Str) {
    my ($id, $) = choose-identity($path, ($draft.name || Str), :text($draft.always));
    add-invariant($path, $draft.always, :name($id), :protects($draft.protects), :when($draft.when));
    say pretty(phrase('add.added-while-coached', id => $id, file => display-name($path)));
    $id;
}
