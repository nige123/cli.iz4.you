# iz4 add: put a promise into the IZ4, coached, in one line, or copied in
# from another IZ4 or a starter pack.
unit module IZ4::Command::Add;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Register;
use IZ4::Intent::Coach;
use IZ4::CLI::Help;
use IZ4::Intent::Pack;
use IZ4::CLI::Screen;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;

sub add-command(Str $kind?, Str $text?, Str :$file, Str :$because, Str :$name, Str :$namespace,
                Str :$where, Str :$when, Str :$protects, Bool :$replace = False, Bool :$force = False, Bool :$established = False) is export {
    my $path = resolve-target($file);
    given ($kind // 'promise').lc {
        when 'invariant' | 'invariants' | 'promise' | 'promises' {
            add-a-promise($path, $text, :$because, :$name, :$namespace, :$where, :$when, :$protects, :$force, :$established);
        }
        when 'for-what' | 'what' | 'is-for-what' { answer-is-for($path, 'IS FOR WHAT', 'for-what', 'what is this for?', $text, :$replace) }
        when 'for-who' | 'who' | 'is-for-who'    { answer-is-for($path, 'IS FOR WHO', 'for-who', 'who is this for?', $text, :$replace) }
        default                                  { refuse-the-kind($kind) }
    }
    0;
}

#| A promise: coached on a terminal when nothing but its words was given,
#| and otherwise added in one line.
sub add-a-promise(IO::Path $path, Str $text, Str :$because, Str :$name, Str :$namespace,
                  Str :$where, Str :$when, Str :$protects, Bool :$force, Bool :$established) {
    my $only-its-words = !($because, $name, $where, $when, $protects).first(*.defined).defined;
    if interactive() && $only-its-words {
        head('add', 'one promise, a question at a time');
        return coach-into($path, :candidate($text), :$namespace);
    }
    user-error("iz4 add coaches you on a terminal; in a script use:\n"
        ~ "  iz4 add promise 'what must remain true' --when='the situation it applies in' --protects='whose what it protects' --name=a-few-words [--established]")
        without $text;
    fast-add($path, $text, :because($protects // $because), :$name, :$namespace, :$force, :reach($when // $where), :$established);
}

#| What the software is for, or who it is for.
sub answer-is-for(IO::Path $path, Str $heading, Str $kind, Str $question, Str $text, Bool :$replace) {
    user-error("iz4 add $kind needs the answer: $question") without $text;
    set-is-for($path, $heading, $text, :$replace);
    answer('add', $heading, [pretty("  ✓ Set $heading.")], [next-line('iz4 check')]);
}

#| A kind IZ4 does not hold: say where it belongs, when that is known.
sub refuse-the-kind(Str $kind) {
    my $singular = $kind.lc.subst(/ 's' $/, '');
    with %ELSEWHERE-FOR{$singular} { user-error($_) }
    user-error("unknown kind '$kind'; IZ4 holds promise, for-what and for-who");
}

#| What comes next for a promise that was just added: its test, and, while
#| it is exploring, the day its words are agreed.
sub next-for-a-new-promise(Str $id, Bool :$established = False --> List) {
    my $short = $id.split('.')[0];
    (next-line("iz4 test $short", 'a test that would fail if it stopped being true'),
     |("then:  iz4 establish $short   (when its words are agreed)" unless $established)).List;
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
        when 'skipped' { say ''; say '  · Nothing added.' }
    }
    0;
}

sub add-what-was-coached(IO::Path $path, %coached, Str :$name, Str :$namespace) {
    my ($id, $) = choose-identity($path, $name, :$namespace, :text(%coached<text>));
    add-invariant($path, %coached<text>, :name($id), :because(%coached<because>), :reach(%coached<reach>));
    say '';
    say pretty("  ✓ Added PROMISE $id to {display-name($path)}, exploring: anyone may change its words while it settles.");
    say '';
    say "  Your intention is recorded. A test that names it is what checks it.";
    say '';
    .say for next-for-a-new-promise($id);
}

# ------------------------------------------------------------ in one line

#| The fast path: no questions, but the same challenges as the coach, as
#| a refusal the person can overrule with --force.  They decide.
sub fast-add(IO::Path $path, Str $text, Str :$because, Str :$name, Str :$namespace, Bool :$force, Str :$reach, Bool :$established = False) {
    cards-of($path);
    user-error("not added: say when it applies with --when='the situation', as WHEN is the first field of a promise")
        if ($reach // '').trim eq '';
    user-error("not added: say whose what it protects with --protects='a customer\'s money', as PROTECTS is the third field. {NOTHING-PROTECTED}")
        if ($because // '').trim eq '';
    challenge-as-the-coach-would($text, $because) unless $force;

    my ($id, $) = choose-identity($path, $name, :$namespace, :$text);
    add-invariant($path, $text, :name($id), :$because, :$reach, :$established);
    answer('add', 'a promise',
        [pretty("  ✓ Added PROMISE $id, {$established ?? 'established' !! 'exploring'}."),
         |para($established ?? 'A change to its words waits for your yes, and a failing linked test holds the commit.'
                             !! 'Anyone may change its words while it settles, and a failing linked test warns.'),
         '  Your intention is recorded. A test that names it is what checks it.'],
        next-for-a-new-promise($id, :$established));
    0;
}

sub challenge-as-the-coach-would(Str $text, Str $because) {
    my %assessed = assess-candidate($text);
    my $signal = %assessed<signal>;
    my $why = do given %assessed<kind> {
        when 'implementation' { "that sounds like an implementation choice ($signal), not an invariant. If it were replaced tomorrow, could it still serve the same people and purpose? If so, record it in an ADR or developer docs instead." }
        when 'mechanism'      { "$signal sounds like how it is done today. What must remain true if it is replaced? Add that instead." }
        when 'requirement'    { "that reads like a requirement or setting ($signal), not enduring intent. Pin it with a test, or say what would let people down if it changed." }
        when 'task'           { "that reads like work to do. Track it in your issues; IZ4 records what must stay true." }
        default               { Str }
    };
    user-error("not added: $why\n(--force adds it anyway, if you have judged that it must remain true)") with $why;
    user-error("not added: PROTECTS restates ALWAYS. What must not be defeated: which person, and what of theirs?\n(--force adds it anyway)")
        if ($because // '').trim && assess-because($text, $because) eq 'circular';
}

# ------------------------------------------------------------ from elsewhere

#| A promise taken from elsewhere.  The IZ4 it lands in still stands alone:
#| the words are copied in under this project's own domain, exploring, and
#| are the owner's from then on.  Nothing links the two files afterwards.
#| Alone it lists what the source offers and adds nothing.
sub add-from-command(Str $source, Str $which?, Str :$name, Str :$namespace, Str :$file, Bool :$json = False, Bool :$brief = False) is export {
    two-machine-forms() if $json && brief-wanted($brief);
    my ($label, $offered) = promises-from($source);
    my @offered = $offered.list;
    return list-what-is-offered(@offered, :$source, :$label, :$json, :$brief) without $which;

    my $path = resolve-target($file);
    cards-of($path);
    user-error("that is this IZ4: a promise is taken from another file or a pack") if is-the-same-iz4($source, $path);
    my %take = @offered.first({ $which eq any(.<short>, .<id> // '') })
        // user-error("$label holds no promise named $which. It holds: {@offered.map(*.<short>).join(', ') || 'none'}");

    my ($id, $) = choose-identity($path, $name // %take<short>, :$namespace);
    add-invariant($path, %take<always>.join('; '), :name($id), :reach(%take<when>),
                  :always(%take<always>.list), :protects(%take<protects>.list));
    answer('add from', $label,
        [pretty("  ✓ Added PROMISE $id, exploring."),
         |para("Its words are those of {%take<origin>}, copied in. From here they are yours: nothing ties this IZ4 to where they came from."),
         '  Your intention is recorded. A test that names it is what checks it.'],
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
        when 'saas'        { return promises-of-pack(SAAS-ESSENTIALS.list, 'the SaaS Essentials pack') }
        when 'sovereignty' { return promises-of-pack(HUMAN-SOVEREIGNTY.list, 'the Human Sovereignty pack') }
    }
    my $theirs = $source.IO.d ?? $source.IO.add(ROOT-NAME) !! $source.IO;
    user-error("no IZ4 at $source: give the path to an IZ4, a directory that holds one, or a pack (saas, sovereignty)")
        unless $theirs.f;
    my $doc = IZ4::Intent::Document.parse($theirs.slurp);
    user-error("$theirs does not read as an IZ4, so nothing can be taken from it: iz4 check --file=$theirs says why")
        unless $doc.ok;
    ("the IZ4 at $theirs", promises-of-file($doc));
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
    my $sc = Screen.new(:command('add from'), :context("{counted(+@offered, 'promise')} in $label"));
    unless @offered { $sc.lines('  It holds no promise of its own.'); return $sc }
    # a name, then its words under it: one chunk each, as a pack is read out
    $sc.lines("  {.<short>}", |para(.<always>.join('; '))) for @offered;
    $sc.lines(|para('None is added until you name one. It arrives under your own domain, exploring, and its words are yours to change.'));
    $sc.lines(next-line("iz4 add from $source {@offered[0]<short>}"));
    $sc;
}
