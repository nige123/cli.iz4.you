unit module IZ4::Gate::Review;

#| Reviewing a change against the invariants.
#|
#| Two layers.  The offline layer is deterministic and honest about how
#| little it knows: it reads the diff and says which invariants the change
#| TOUCHES, by the invariant's own words turning up in changed lines or
#| file names, and asks a person to look.  It never says a change keeps
#| or breaks anything.
#|
#| The agent layer, opt-in like 'iz4 suggest', hands the diff and the
#| effective invariants to the developer's own agent command and asks for
#| an assessment per invariant in the protocol's honesty vocabulary, plus
#| any candidate invariant the change reveals.  A candidate is only ever
#| shown; the coach adds it, and only on a person's yes.

use IZ4::Settings;
use IZ4;
use IZ4::Intent::Document;
use IZ4::Git;

#| The five honesty levels, from the agent protocol.
constant @ASSESSMENTS is export =
    <mechanically-verified supported-by-evidence apparently-consistent uncertain conflicting>;

# ---------------------------------------------------------------- the diff

#| The change to review, as a unified diff.  @range is what a person
#| would give git diff: nothing (working tree against HEAD), one revision
#| (that commit), or A..B.  :$staged reviews the index.  Returns (diff,
#| description); dies through git-error when there is no repository.
sub change-diff(IO::Path $iz4, *@range, Bool :$staged = False --> List) is export {
    my ($described, @command) = which-diff(@range, :$staged);
    my ($rc, $out, $err) = git($iz4, |@command);
    return ($out, $described) if $rc == 0;
    X::IZ4.new(message => $rc == 127 ?? $err.trim !! "git: {$err.trim.lines.head // 'diff failed'}").throw;
}

#| How the change is described to a person, then what Git is asked for.
sub which-diff(@range, Bool :$staged --> List) {
    return ('staged changes', 'diff', '--no-color', '--cached')               if $staged;
    return ('working tree against HEAD', 'diff', '--no-color', 'HEAD')        unless @range;
    return ("commit {@range[0]}", 'show', '--no-color', '--format=', @range[0]) if @range == 1 && !@range[0].contains('..');
    (@range.join(' '), 'diff', '--no-color', |@range);
}

#| The commits about to be pushed: upstream..HEAD, or the last few when
#| the branch has no upstream yet.
sub push-range(IO::Path $iz4 --> Str) is export {
    my ($rc, $out, $) = git($iz4, 'rev-parse', '--abbrev-ref', '--symbolic-full-name', '@{u}');
    return "{$out.trim}..HEAD" if $rc == 0 && $out.trim;
    my ($rc2, $list, $) = git($iz4, 'rev-list', '--max-count=6', 'HEAD');
    my @hashes = $list.lines;
    @hashes > 1 ?? "{@hashes[*-1]}..HEAD" !! 'HEAD';
}

# ------------------------------------------------------------ offline layer

my constant STOPWORDS = set <
    a an the and or but of to for in on at by with from as is are was were be
    been being it its they them their this that these those there must should
    has have had do does did not no never always can cannot will would shall
    may might so because since why then than we our us you your he she his her
    him who whom which what when where how all any each every only just very
    also still stay stays remain remains true into onto over under after before
    without within about between through during while same other another one
    two more most some such both either neither own same person people someone
    anyone nobody something anything nothing ever once again here there where
    made make makes making take takes taken taking give gives given get gets
    got put puts use uses used using keep keeps kept let lets say says said
    see sees seen way ways thing things time times new old
>;

#| A word reduced to a rough stem, so 'prices' meets 'price' and
#| 'printed' meets 'printing'.
sub stem(Str $w --> Str) { without-a-verb-ending(singular($w.lc)) }

sub singular(Str $s --> Str) {
    return $s.subst(/ 'ies' $ /, 'y') if $s ~~ / 'ies' $ / && $s.chars > 5;
    return $s.subst(/ 'es' $ /, '')   if $s ~~ / [s|x|z|ch|sh] 'es' $ / && $s.chars > 5;
    return $s.subst(/ 's' $ /, '')    if $s ~~ / <-[s]> 's' $ / && $s.chars > 4;
    $s;
}

sub without-a-verb-ending(Str $s --> Str) {
    my $ending = ('ing', 'ed', 'er').first({ $s.chars - .chars >= 4 && $s.ends-with($_) }) // return $s;
    my $stem   = $s.substr(0, $s.chars - $ending.chars);
    $stem ~~ / (<[a..z]>) $0 $ / ?? $stem.chop !! $stem;      # stopped -> stop
}

#| The words an invariant is about: its own nouns and verbs, stemmed,
#| without the grammar words that every sentence shares.
sub invariant-terms(Str $text --> Set) is export {
    $text.lc.comb(/ <[a..z0..9]> ** 4..* /).grep({ $_ ∉ STOPWORDS }).map(&stem).grep(*.chars >= 4).Set;
}

#| The changed lines and file names in a diff, as stemmed words.
sub diff-terms(Str $diff --> Hash) is export {
    my %where;   # term => set of "file" or "line"
    for $diff.lines -> $line {
        my $file = file-named-on($line);
        %where{$_}{'file'} = True for words-in($file // '').map(&stem);
        next if $file.defined || !is-a-changed-line($line);
        %where{$_}{'line'} = True for words-in($line.substr(1)).grep({ $_ ∉ STOPWORDS }).map(&stem);
    }
    %where;
}

sub words-in(Str $text --> List) { $text.lc.comb(/ <[a..z0..9]> ** 4..* /).List }

#| The file a diff's '+++' line names, or nothing on any other line.
sub file-named-on(Str $line --> Str) { $line ~~ /^ '+++ ' ['b/']? (.+) $/ ?? ~$0 !! Str }

sub is-a-changed-line(Str $line --> Bool) {
    return False if $line.starts-with('---') || $line.starts-with('+++') || $line.starts-with('@@') || $line.starts-with('diff ') || $line.starts-with('index ');
    $line.starts-with('+') || $line.starts-with('-');
}

#| Which of the project's promises a change touches, by their own words
#| turning up in it.  Returns a list of hashes: id, text, because, terms
#| (the words that matched).  A promise counts as touched when at
#| least two of its words appear, or one word that is rare enough to be
#| specific.  This is a pointer for a person, not a judgement.
sub touched-invariants(IZ4::Intent::Document $doc, Str $diff --> List) is export {
    my %in = diff-terms($diff);
    my @out;
    for $doc.invariants -> $inv {
        my $terms = invariant-terms($inv.text);
        my @hit = $terms.keys.grep({ %in{$_}:exists }).sort;
        my $specific = @hit.grep(*.chars >= 8);
        next unless @hit >= 2 || $specific;
        next without $inv.id;
        @out.push: %( id => $inv.id, text => $inv.text, because => $inv.because, terms => @hit );
    }
    @out;
}

#| The offline report, as lines.
sub offline-report(IZ4::Intent::Document $doc, Str $diff, Str :$what --> List) is export {
    my @touched = touched-invariants($doc, $diff);
    my $files = $diff.lines.grep(*.starts-with('+++ ')).elems;
    return ("Nothing to review: no change in $what.",) unless $diff.trim;
    my $own = $doc.invariants.elems;
    my $against = $own == 1 ?? "the project's one promise" !! "the project's $own promises";
    my @out = "Reviewed $what: $files file" ~ ($files == 1 ?? '' !! 's') ~ " changed, against the foundation and $against.";
    @out.append: what-it-touches($doc, @touched) if @touched;
    @out.push: "No promise's own words appear in the change. That means little: read the change against 'iz4 invariants' if it is consequential."
        unless @touched;
    @out.push: "Offline: nothing here says the change keeps or breaks an invariant; only a person or a review can.";
    @out;
}

sub what-it-touches(IZ4::Intent::Document $doc, @touched --> List) {
    my @lines = "This change touches, by its own words, {@touched.map({ label($doc, .<id>) }).join(', ')}. Look at each before you push:";
    for @touched -> %t {
        @lines.push: "  {label($doc, %t<id>)}: {short(%t<text>)}";
        @lines.push: "    PROTECTS {short(%t<because>)}" if %t<because>;
        @lines.push: "    matched: {%t<terms>.join(', ')}";
    }
    @lines.List;
}

#| How an invariant is named to a reader: its name.
sub label(IZ4::Intent::Document $doc, Str $id --> Str) { $id }

sub short(Str $s --> Str) { $s.chars > CHANGED-LINE ?? $s.substr(0, CHANGED-LINE - 3).trim-trailing ~ '...' !! $s }

# -------------------------------------------------------------- agent layer

#| The prompt for an agent review.  It asks for honest assessments in the
#| protocol's vocabulary, and for candidates only where the change
#| reveals enduring intent - fewer, stronger, none is fine.  A candidate
#| is a promise in the making: what must remain true, and whose what it
#| protects; the reply form carries the latter after BECAUSE:, which is
#| what parse-review reads.
sub review-prompt(Str :$effective!, Str :$diff!, Str :$what = 'this change' --> Str) is export {
    q:to/END/ ~ $effective.trim ~ "\n\n=== the change ($what) ===\n" ~ $diff.trim ~ "\n=== end of change ===\n";
    You are reviewing a change to a system that keeps an IZ4 file.  IZ4
    means Is For: it says what the system is for, who it is for, and the
    few invariants that must remain true to keep serving them.

    Do two things, and nothing else.

    1. For each invariant the change could affect, assess it.  Use exactly
       one of these words, and mean it:
         mechanically-verified  a test or check in the change proves it
         supported-by-evidence  the diff shows it is kept, and you can point at it
         apparently-consistent  nothing in the diff works against it
         uncertain              the diff does not show enough to say
         conflicting            the diff works against it, and you can point at it
       Cite the lines or files you relied on.  Say 'uncertain' rather than
       guess.  Do not list invariants the change plainly does not touch.

    2. Only if the change reveals enduring intent that the IZ4 does not yet
       state, propose it.  The golden test: if the whole system were
       rewritten tomorrow, would we regret not telling the people rebuilding
       it this?  A new behaviour, a passing test, a refactor or a setting is
       not a promise.  Propose at most 2, classed STRONG or POSSIBLE.
       For each give a concise, accurate, understandable statement of what
       must ALWAYS remain true, one sentence saying whose what it PROTECTS
       (what a person would lose if it stopped holding), and the evidence
       that would show it holds (a test, a check, a review).
       None is a fine answer.  Never invent intent: where it depends on
       the owner, class it POSSIBLE and say the question.

    Reply with one item per line and nothing else, in exactly this form:
    INVARIANT its-name | assessment | evidence, citing lines or files
    (its-name is the invariant's full name exactly as the IZ4 gives it after PROMISE or FOUNDATION)
    CANDIDATE | STRONG or POSSIBLE | what must remain true | BECAUSE: whose what it protects | EVIDENCE: what would show it holds

    The IZ4, effective invariants:
    END
}

#| Read the agent's reply.  Unknown lines are ignored; candidates are
#| capped so a flood never reaches the person.
sub parse-review(Str $reply --> Hash) is export {
    my %r = assessments => [], candidates => [];
    for $reply.lines -> $raw {
        my @fields = $raw.trim.subst(/^ <[\-*•]> \s* /, '').split(/\s* '|' \s*/)».trim;
        next unless @fields >= 2;
        %r<assessments>.push($_) with assessment-on(@fields);
        %r<candidates>.push($_)  with candidate-on(@fields);
    }
    %r<candidates> = [%r<candidates>.head(REVIEW-CANDIDATES-KEPT)];
    %r;
}

#| "INVARIANT its-name | assessment | evidence", or nothing.
sub assessment-on(@fields) {
    return Nil unless @fields[0] ~~ /:i^ 'invariant' \s+ (\S+) [ \s+ '-' .* ]? $/;
    my $id    = ~$0;
    my $level = @fields[1].lc.subst(/\s+/, '-', :g);
    return Nil unless $level eq any(@ASSESSMENTS);
    %( :$id, :$level, evidence => @fields[2] // '' );
}

#| "CANDIDATE | STRONG or POSSIBLE | words | BECAUSE: ... | EVIDENCE: ...",
#| or nothing.
sub candidate-on(@fields) {
    return Nil unless @fields[0] ~~ /:i^ 'candidate' $/ && @fields >= 3;
    my $class = @fields[1].uc;
    return Nil unless $class eq 'STRONG' | 'POSSIBLE';
    my %candidate = :$class, text => @fields[2], because => '', evidence => '';
    for @fields[3 .. *] -> $part {
        %candidate<because>  = ~$0 if $part ~~ /:i^ 'because' ':'? \s* (.*) $/;
        %candidate<evidence> = ~$0 if $part ~~ /:i^ 'evidence' ':'? \s* (.*) $/;
    }
    %candidate;
}

#| The agent's assessments as report lines, worded as opinions.
sub assessment-lines(%review, IZ4::Intent::Document $doc --> List) is export {
    my @out;
    unless %review<assessments> {
        @out.push: 'The agent named no invariant the change could affect.';
        return @out;
    }
    @out.push: "The agent's assessment (an opinion with evidence, not a proof):";
    for %review<assessments>.list -> %a {
        my $inherited = is-foundation-id(%a<id>);
        @out.push: "  {label($doc, %a<id>)}" ~ ($inherited ?? ' (foundation)' !! '');
        @out.push: sprintf('      %-22s %s', %a<level>, %a<evidence>);
    }
    @out;
}

# ---------------------------------------------------------------- the hook

constant HOOK-MARK = '# iz4 review hook';

#| The advisory pre-push hook: reviews what is about to be pushed and
#| never blocks unless IZ4_REVIEW_STRICT is set.
sub hook-text(--> Str) is export {
    qq:to/END/;
    #!/bin/sh
    {HOOK-MARK} (written by 'iz4 review install'; delete this file to remove it)
    command -v iz4 >/dev/null 2>&1 || exit 0
    if [ -n "\$IZ4_REVIEW_STRICT" ]; then iz4 review --for-push --strict; else iz4 review --for-push; exit 0; fi
    END
}

#| Write the hook.  Refuses to replace a hook that is not ours unless
#| :force.  Returns 'installed', 'unchanged' or 'updated'.
sub install-hook(IO::Path $iz4, Bool :$force = False, Str :$hook = 'pre-push', Str :$text = hook-text(),
                 Str :$mark = HOOK-MARK, Str :$manual = 'iz4 review --for-push' --> Str) is export {
    my ($rc, $out, $err) = git($iz4, 'rev-parse', '--git-path', "hooks/$hook");
    X::IZ4.new(message => 'not in a Git repository; a hook needs one').throw if $rc != 0;
    # With core.hooksPath set, Git runs hooks from that directory, which is
    # often shared by every repository on the machine: iz4 never writes
    # there, since a hook for this repository would then run everywhere.
    my ($hrc, $hpath, $) = git($iz4, 'config', '--get', 'core.hooksPath');
    if $hrc == 0 && $hpath.trim ne '' {
        X::IZ4.new(message => "core.hooksPath is set to {$hpath.trim}, so Git runs hooks from there, not from .git/hooks; "
            ~ "iz4 does not write into a shared hooks directory.\nnext: add this line to {$hpath.trim}/$hook yourself: $manual").throw;
    }
    my $file = $out.trim.IO;
    $file = $iz4.parent.add($file) unless $file.is-absolute;
    if $file.e {
        my $current = $file.slurp;
        return 'unchanged' if $current eq $text;
        X::IZ4.new(message => "{$file} exists and is not the iz4 hook; pass --force to replace it, or call $manual from it").throw
            unless $current.contains($mark) || $force;
        $file.spurt($text);
        $file.chmod(0o755);
        return 'updated';
    }
    $file.parent.mkdir;
    $file.spurt($text);
    $file.chmod(0o755);
    'installed';
}
