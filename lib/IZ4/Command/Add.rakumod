# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 add: put a promise into the IZ4, coached, in one line, or copied in
# from another IZ4 or a starter pack.
unit module IZ4::Command::Add;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Register;
use IZ4::Intent::Coach;
use IZ4::Intent::Coach::Words;
use IZ4::CLI::Help;
use IZ4::Intent::Pack;
use IZ4::CLI::Screen;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;
use IZ4::Command::Add::Words;
use IZ4::Words;

sub add-command(Str $kind?, Str $text?, Str :$file, Str :$because, Str :$name, Str :$namespace,
                Str :$where, Str :$when, Str :$protects, Bool :$replace = False, Bool :$force = False, Bool :$established = False) is export {
    my $path = resolve-target($file);
    given ($kind // 'promise').lc {
        when 'invariant' | 'invariants' | 'promise' | 'promises' {
            add-a-promise($path, $text, :$because, :$name, :$namespace, :$where, :$when, :$protects, :$force, :$established);
        }
        when 'for-what' | 'what' | 'is-for-what' { answer-is-for($path, 'IS FOR WHAT', 'for-what', phrase('add.what-is-this-for'), $text, :$replace) }
        when 'for-who' | 'who' | 'is-for-who'    { answer-is-for($path, 'IS FOR WHO', 'for-who', phrase('add.who-is-this-for'), $text, :$replace) }
        default                                  { refuse-the-kind($kind) }
    }
    0;
}

#| A promise: coached on a terminal when nothing but its words was given,
#| and otherwise added in one line.
sub add-a-promise(IO::Path $path, Str $text, Str :$because, Str :$name, Str :$namespace,
                  Str :$where, Str :$when, Str :$protects, Bool :$force, Bool :$established) {
    my $only-its-words = !($because, $name, $where, $when, $protects).first(*.defined).defined;
    if interactive() and $only-its-words {
        head('add', phrase('add.one-promise-at-a-time'));
        return coach-into($path, :candidate($text), :$namespace);
    }
    user-error(phrase('add.coached-on-a-terminal')) without $text;
    fast-add($path, $text, :because($protects // $because), :$name, :$namespace, :$force, :reach($when // $where), :$established);
}

#| What the software is for, or who it is for.
sub answer-is-for(IO::Path $path, Str $heading, Str $kind, Str $question, Str $text, Bool :$replace) {
    user-error(phrase('add.needs-the-answer', kind => $kind, question => $question)) without $text;
    set-is-for($path, $heading, $text, :$replace);
    answer('add', $heading, [pretty(phrase('add.set-heading', heading => $heading))], [next-line('iz4 check')]);
}

#| A kind IZ4 does not hold: say where it belongs, when that is known.
sub refuse-the-kind(Str $kind) {
    my $singular = $kind.lc.subst(/ 's' $/, '');
    with %ELSEWHERE-FOR{$singular} { user-error($_) }
    user-error(phrase('add.unknown-kind', kind => $kind));
}

#| What comes next for a promise that was just added: its test, and, while
#| it is exploring, the day its words are agreed.
sub next-for-a-new-promise(Str $id, Bool :$established = False --> List) {
    my $short = $id.split('.')[0];
    (next-line(phrase('add.its-test', short => $short), phrase('add.a-test-that-names-it')), |(phrase('add.then-establish', short => $short) unless $established)).List;
}

# ------------------------------------------------------------ coached

#| Coach one promise into $path.  Always exit 0: deciding not to add
#| something is a good outcome, not an error.
sub coach-into(IO::Path $path, Str :$candidate, Str :$suggested-because, Str :$name, Str :$namespace --> Int) is export {
    my $doc = cards-of($path);
    my %coached = coach-invariant(
        :&ask, :&tell, :$candidate, :$suggested-because,
        for-what => $doc.for-what,
        for-who  => $doc.for-who);
    given %coached<outcome> {
        when 'add'     { add-what-was-coached($path, %coached, :$name, :$namespace) }
        when 'skipped' { say ''; say phrase('add.nothing-added') }
    }
    0;
}

sub add-what-was-coached(IO::Path $path, %coached, Str :$name, Str :$namespace) {
    my ($id, $) = choose-identity($path, $name, :$namespace, :text(%coached<text>));
    add-invariant($path, %coached<text>, :name($id), :because(%coached<because>), :reach(%coached<reach>));
    say '';
    say pretty(phrase('add.added-while-coached', id => $id, file => display-name($path)));
    say '';
    say phrase('add.intention-recorded');
    say '';
    .say for next-for-a-new-promise($id);
}

# ------------------------------------------------------------ in one line

#| The fast path: no questions, but the same challenges as the coach, as
#| a refusal the person can overrule with --force.  They decide.
sub fast-add(IO::Path $path, Str $text, Str :$because, Str :$name, Str :$namespace, Bool :$force, Str :$reach, Bool :$established = False) {
    cards-of($path);
    user-error(phrase('add.say-when-it-applies')) if ($reach // '').trim eq '';
    user-error(phrase('add.say-whose-what', nothing-protected => phrase('coach.nothing-protected'))) if ($because // '').trim eq '';
    challenge-as-the-coach-would($text, $because) unless $force;

    my ($id, $) = choose-identity($path, $name, :$namespace, :$text);
    add-invariant($path, $text, :name($id), :$because, :$reach, :$established);
    answer('add', 'a promise',
        [pretty(added($id, :$established)), |para(how-it-is-held(:$established)), phrase('add.intention-recorded')],
        next-for-a-new-promise($id, :$established));
    0;
}

sub challenge-as-the-coach-would(Str $text, Str $because) {
    my %assessed = assess-candidate($text);
    with not-an-invariant(%assessed<kind> // '', %assessed<signal>) -> $why { user-error(phrase('add.not-added', why => $why)) }
    user-error(phrase('add.protects-restates-always')) if ($because // '').trim and assess-because($text, $because) eq 'circular';
}

# ------------------------------------------------------------ from elsewhere

#| A promise taken from elsewhere.  The IZ4 it lands in still stands alone:
#| the words are copied in under this project's own domain, exploring, and
#| are the owner's from then on.  Nothing links the two files afterwards.
#| Alone it lists what the source offers and adds nothing.
sub add-from-command(Str $source, Str $which?, Str :$name, Str :$namespace, Str :$file, Bool :$json = False, Bool :$brief = False) is export {
    two-machine-forms() if $json and brief-wanted($brief);
    my ($label, $offered) = promises-from($source);
    my @offered = $offered.list;
    return list-what-is-offered(@offered, :$source, :$label, :$json, :$brief) without $which;

    my $path = resolve-target($file);
    cards-of($path);
    user-error(phrase('add.that-is-this-iz4')) if is-the-same-iz4($source, $path);
    my %take = @offered.first({ $which eq any(.<short>, .<id> // '') })
        // user-error(holds-no-promise-named($label, $which, @offered));

    my ($id, $) = choose-identity($path, $name // %take<short>, :$namespace);
    add-invariant($path, %take<always>.join('; '), :name($id), :reach(%take<when>),
                  :always(%take<always>.list), :protects(%take<protects>.list));
    answer('add from', $label,
        [pretty(added($id)), |para(phrase('add.copied-in-from', origin => %take<origin>)), phrase('add.intention-recorded')],
        next-for-a-new-promise($id));
    0;
}

sub is-the-same-iz4(Str $source, IO::Path $path --> Bool) {
    return False unless $source.IO.e;
    my $theirs = $source.IO.d ?? $source.IO.add(ROOT-NAME) !! $source.IO;
    $theirs.resolve eq $path.resolve;
}

#| The promises a source offers: a starter pack by its word, or another IZ4
#| by its path (the file, or a directory that holds one).  Each is its short
#| name, its words, and where it came from, as a person would say it.
sub promises-from(Str $source --> List) {
    given $source {
        when 'saas'        { return promises-of-pack(SAAS-ESSENTIALS.list, pack-name()<saas>) }
        when 'sovereignty' { return promises-of-pack(HUMAN-SOVEREIGNTY.list, pack-name()<sovereignty>) }
    }
    my $theirs = $source.IO.d ?? $source.IO.add(ROOT-NAME) !! $source.IO;
    user-error(phrase('add.no-iz4-at', source => $source)) unless $theirs.f;
    my $doc = IZ4::Intent::Document.parse($theirs.slurp);
    user-error(phrase('add.does-not-read', theirs => $theirs)) unless $doc.ok;
    (phrase('add.the-iz4-at', theirs => $theirs), promises-of-file($doc));
}

sub promises-of-pack(@cards, Str $label --> List) {
    my sub name-from(Str $title) { $title.lc.subst(/ <-[a..z0..9]>+ /, '-', :g).subst(/ ^ '-' | '-' $ /, '', :g) }
    ($label, @cards.map({
        %( short => name-from(.<title>), when => .<when>, always => (.<always>,), protects => (.<protects>,), origin => $label )
    }).List);
}

sub promises-of-file(IZ4::Intent::Document $doc --> List) {
    my $domain = $doc.domain // '';
    # the name without the domain; a name from another domain is known by its first word
    my sub short-of(Str $id) {
        my $short = short-name($id, $domain);
        $short eq $id ?? $id.split('.')[0] !! $short.split('.').tail;
    }
    $doc.invariants.grep({ .id.defined && (.kind // '') eq 'PROMISE' }).map({
        %( short    => short-of(.id),
           id       => .id,
           when     => .reach // '',
           always   => .always-items.List,
           protects => .protects-items.List,
           origin   => .id )
    }).List;
}

#| What a source offers, and nothing added: the document, the records, or
#| the screen that reads them out.
sub list-what-is-offered(@offered, Str :$source!, Str :$label!, Bool :$json, Bool :$brief --> Int) {
    if $json {
        say json-encode(%(
            schema       => 'iz4-add-from/1',
            source       => $source,
            adds_nothing => True,
            promises     => @offered.map({ %( name => .<short>, when => .<when>, always => .<always>.Array, protects => .<protects>.Array ) }).Array ));
        return 0;
    }
    if brief-wanted($brief) {
        say (.<short>, .<when>, .<always>.join('; '), .<protects>.join('; ')).join("\t") for @offered;
        return 0;
    }
    print offered-screen(@offered, :$source, :$label).screen;
    0;
}

sub offered-screen(@offered, Str :$source!, Str :$label! --> Screen) {
    my $sc = Screen.new(:command('add from'), :context(promises-in(+@offered, $label)));
    unless @offered { $sc.lines(phrase('add.holds-no-promise')); return $sc }
    # a name, then its words under it: one chunk each, as a pack is read out
    $sc.lines("  {.<short>}", |para(.<always>.join('; '))) for @offered;
    $sc.lines(|para(phrase('add.none-is-added')));
    $sc.lines(next-line("iz4 add from $source {@offered[0]<short>}"));
    $sc;
}
