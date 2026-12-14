# iz4 add: put a promise into the IZ4, coached, in one line, or copied in
# from another IZ4 or a starter pack.
unit module IZ4::Command::Add;

use IZ4;
use IZ4::Register;
use IZ4::Coach;
use IZ4::Help;
use IZ4::Pack;
use IZ4::Screen;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;

#| Coach one promise into $path.  Always exit 0: deciding not to add
#| something is a good outcome, not an error.
sub coach-into(IO::Path $path, Str :$candidate, Str :$suggested-because, Str :$name, Str :$namespace --> Int) is export {
    my $doc = cards-of($path);
    my %r = coach-invariant(
        :&ask, :&tell, :$candidate, :$suggested-because,
        for-what => $doc.for-what, for-who => $doc.for-who);
    given %r<outcome> {
        when 'add' {
            my ($id, $ns) = choose-identity($path, $name, :$namespace, :text(%r<text>));
            add-invariant($path, %r<text>, :name($id), :because(%r<because>), :reach(%r<reach>));
            say '';
            say pretty("  ✓ Added PROMISE $id to {display-name($path)}, exploring: anyone may change its words while it settles.");
            say '';
            say "  Your intention is recorded. A test that names it is what checks it.";
            say '';
            say next-line("iz4 test {$id.split('.')[0]}", 'a test that would fail if it stopped being true');
            say "then:  iz4 establish {$id.split('.')[0]}   (when its words are agreed)";
        }
        when 'skipped' { say ''; say '  · Nothing added.' }
    }
    0;
}

#| The promises a source offers: a starter pack by its word, or another IZ4
#| by its path (the file, or a directory that holds one).  Each is its short
#| name, its words, and where it came from, as a person would say it.
sub promises-from(Str $source --> List) {
    my %packs = saas => (SAAS-ESSENTIALS.list, 'the SaaS Essentials pack'), sovereignty => (HUMAN-SOVEREIGNTY.list, 'the Human Sovereignty pack');
    with %packs{$source} -> ($cards, $label) {
        return ($label, $cards.map({
            %( short => .<title>.lc.subst(/ <-[a..z0..9]>+ /, '-', :g).subst(/ ^ '-' | '-' $ /, '', :g),
               when => .<when>, always => (.<always>,), protects => (.<protects>,), origin => $label )
        }).List);
    }
    my $p = $source.IO;
    $p = $p.add(ROOT-NAME) if $p.d;
    user-error("no IZ4 at $source: give the path to an IZ4, a directory that holds one, or a pack (saas, sovereignty)") unless $p.f;
    my $doc = IZ4::Document.parse($p.slurp);
    user-error("$p does not read as an IZ4, so nothing can be taken from it: iz4 check --file=$p says why") unless $doc.ok;
    my $domain = $doc.domain // '';
    ("the IZ4 at $p", $doc.invariants.grep({ .id.defined && (.kind // '') eq 'PROMISE' }).map({
        %( short => ($domain ne '' && .id.ends-with(".$domain") ?? .id.substr(0, * - $domain.chars - 1) !! .id.split('.')[0]).split('.').tail,
           id => .id, when => .reach // '', always => .always-items.List, protects => .protects-items.List, origin => .id )
    }).List);
}

#| A promise taken from elsewhere.  The IZ4 it lands in still stands alone:
#| the words are copied in under this project's own domain, exploring, and
#| are the owner's from then on.  Nothing links the two files afterwards.
#| Alone it lists what the source offers and adds nothing.
sub add-from-command(Str $source, Str $which?, Str :$name, Str :$namespace, Str :$file, Bool :$json = False, Bool :$brief = False) is export {
    two-machine-forms() if $json && brief-wanted($brief);
    my ($label, $offered) = promises-from($source);
    my @offered = $offered.list;
    without $which {
        if $json {
            say json-encode(%( schema => 'iz4-add-from/1', source => $source, adds_nothing => True,
                               promises => @offered.map({ %( name => .<short>, when => .<when>, always => .<always>.Array, protects => .<protects>.Array ) }).Array ));
            return 0;
        }
        if brief-wanted($brief) {
            say (.<short>, .<when>, .<always>.join('; '), .<protects>.join('; ')).join("\t") for @offered;
            return 0;
        }
        my $n = +@offered;
        my $sc = Screen.new(:command('add from'), :context("{$n} promise{$n == 1 ?? '' !! 's'} in $label"));
        if @offered {
            # a name, then its words under it: one chunk each, as a pack is read out
            $sc.lines("  {.<short>}", |para(.<always>.join('; '))) for @offered;
            $sc.lines(|para('None is added until you name one. It arrives under your own domain, exploring, and its words are yours to change.'));
            $sc.lines(next-line("iz4 add from $source {@offered[0]<short>}"));
        }
        else { $sc.lines('  It holds no promise of its own.') }
        print $sc.screen;
        return 0;
    }
    my $path = resolve-target($file);
    cards-of($path);
    user-error("that is this IZ4: a promise is taken from another file or a pack") if $source.IO.e && ($source.IO.d ?? $source.IO.add(ROOT-NAME) !! $source.IO).resolve eq $path.resolve;
    my %take = @offered.first({ $which eq any(.<short>, .<id> // '') })
        // user-error("$label holds no promise named $which. It holds: {@offered.map(*.<short>).join(', ') || 'none'}");
    my ($id, $ns) = choose-identity($path, $name // %take<short>, :$namespace);
    add-invariant($path, %take<always>.join('; '), :name($id), :reach(%take<when>), :always(%take<always>.list), :protects(%take<protects>.list));
    my $short = $id.split('.')[0];
    answer('add from', $label,
        [pretty("  ✓ Added PROMISE $id, exploring."),
         |para("Its words are those of {%take<origin>}, copied in. From here they are yours: nothing ties this IZ4 to where they came from."),
         '  Your intention is recorded. A test that names it is what checks it.'],
        [next-line("iz4 test $short", 'a test that would fail if it stopped being true'),
         "then:  iz4 establish $short   (when its words are agreed)"]);
    0;
}

sub add-command(Str $kind?, Str $text?, Str :$file, Str :$because, Str :$name, Str :$namespace,
                Str :$where, Str :$when, Str :$protects, Bool :$replace = False, Bool :$force = False, Bool :$established = False) is export {
    my $path = resolve-target($file);
    my $k = ($kind // 'promise').lc;
    given $k {
        when 'invariant' | 'invariants' | 'promise' | 'promises' {
            if interactive() && !$because.defined && !$name.defined && !$where.defined && !$when.defined && !$protects.defined {
                head('add', 'one promise, a question at a time');
                return coach-into($path, :candidate($text), :$namespace);
            }
            user-error("iz4 add coaches you on a terminal; in a script use:\n"
                ~ "  iz4 add promise 'what must remain true' --when='the situation it applies in' --protects='whose what it protects' --name=a-few-words [--established]")
                without $text;
            fast-add($path, $text, :because($protects // $because), :$name, :$namespace, :$force, :reach($when // $where), :$established);
        }
        when 'for-what' | 'what' | 'is-for-what' {
            user-error('iz4 add for-what needs the answer: what is this for?') without $text;
            set-is-for($path, 'IS FOR WHAT', $text, :$replace);
            answer('add', 'IS FOR WHAT', [pretty('  ✓ Set IS FOR WHAT.')], [next-line('iz4 check')]);
        }
        when 'for-who' | 'who' | 'is-for-who' {
            user-error('iz4 add for-who needs the answer: who is this for?') without $text;
            set-is-for($path, 'IS FOR WHO', $text, :$replace);
            answer('add', 'IS FOR WHO', [pretty('  ✓ Set IS FOR WHO.')], [next-line('iz4 check')]);
        }
        default {
            my $singular = $k.subst(/ 's' $/, '');
            with %ELSEWHERE-FOR{$singular} { user-error($_) }
            user-error("unknown kind '$kind'; IZ4 holds promise, for-what and for-who");
        }
    }
    0;
}

#| The fast path: no questions, but the same challenges as the coach, as
#| a refusal the person can overrule with --force.  They decide.
sub fast-add(IO::Path $path, Str $text, Str :$because, Str :$name, Str :$namespace, Bool :$force, Str :$reach, Bool :$established = False) {
    cards-of($path);
    user-error("not added: say when it applies with --when='the situation', as WHEN is the first field of a promise") if ($reach // '').trim eq '';
    user-error("not added: say whose what it protects with --protects='a customer\'s money', as PROTECTS is the third field. {NOTHING-PROTECTED}") if ($because // '').trim eq '';
    unless $force {
        my %a = assess-candidate($text);
        my $why = do given %a<kind> {
            when 'implementation' { "that sounds like an implementation choice ({%a<signal>}), not an invariant. If it were replaced tomorrow, could it still serve the same people and purpose? If so, record it in an ADR or developer docs instead." }
            when 'mechanism'      { "{%a<signal>} sounds like how it is done today. What must remain true if it is replaced? Add that instead." }
            when 'requirement'    { "that reads like a requirement or setting ({%a<signal>}), not enduring intent. Pin it with a test, or say what would let people down if it changed." }
            when 'task'           { "that reads like work to do. Track it in your issues; IZ4 records what must stay true." }
            default               { Str }
        }
        user-error("not added: $why\n(--force adds it anyway, if you have judged that it must remain true)") with $why;
        if ($because // '').trim && assess-because($text, $because) eq 'circular' {
            user-error("not added: PROTECTS restates ALWAYS. What must not be defeated: which person, and what of theirs?\n(--force adds it anyway)");
        }
    }
    my ($id, $ns) = choose-identity($path, $name, :$namespace, :$text);
    add-invariant($path, $text, :name($id), :$because, :$reach, :$established);
    my $short = $id.split('.')[0];
    answer('add', 'a promise',
        [pretty("  ✓ Added PROMISE $id, {$established ?? 'established' !! 'exploring'}."),
         |para($established ?? 'A change to its words waits for your yes, and a failing linked test holds the commit.'
                             !! 'Anyone may change its words while it settles, and a failing linked test warns.'),
         '  Your intention is recorded. A test that names it is what checks it.'],
        [next-line("iz4 test $short", 'a test that would fail if it stopped being true'),
         |("then:  iz4 establish $short   (when its words are agreed)" unless $established)]);
}
