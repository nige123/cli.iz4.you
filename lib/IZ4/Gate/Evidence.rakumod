unit module IZ4::Gate::Evidence;

#| Evidence that an invariant is kept.
#|
#| A checker cannot verify prose, but a test can pin the behaviour an
#| invariant describes, and a test that names its invariant can be found.
#| The convention is the invariant's own name: a test file that contains
#| its full identity (owner-adjusted.prices.honeywillow.com, in a comment,
#| a test name, anywhere) is evidence named for that invariant.  The name
#| is the whole link: no number, no position in the file, no quoted
#| words.  'iz4 check' reports which invariants have such a test, which
#| have only a scaffold, and which have nothing.
#|
#| 'iz4 test' writes the scaffold: one test file per promise without
#| evidence, in the repository's own test language, carrying the
#| promise's ALWAYS and PROTECTS, and failing until a person replaces the
#| placeholder with an assertion that would fail if the promise stopped
#| being true.  A scaffold is born red on purpose: a test that cannot fail
#| is not evidence, and a scaffold is not counted as evidence until its
#| placeholder is gone.  The name counts only as a whole: a longer name
#| that merely contains it (x.owner-adjusted.prices.honeywillow.com) is a
#| different invariant.
#|

use IZ4::Settings;
use IZ4::Intent::Document;

#| The phrase a scaffold carries until it is written; its presence marks
#| a file as scaffolded rather than as evidence.
constant PLACEHOLDER is export = 'not yet tested: replace this with an assertion that would fail if the invariant stopped being true';

#| The line an agent-drafted test carries until a person has reviewed it;
#| its presence marks a file as drafted rather than as evidence.  Remove
#| the line once you have read the test, run it, and seen that it could
#| fail.
constant DRAFT-MARK is export = 'iz4 draft: an agent wrote this test; review it, run it, make sure it can fail, then delete this line';

#| Directories and file names that hold tests, by convention across
#| languages.  Only these are searched, so prose elsewhere that happens to
#| names an invariant is never mistaken for a test.
my @TEST-DIRS  = <t test tests spec specs __tests__ features>;
my regex test-file-name { [ '_test' | '.test' | '.spec' | '_spec' | 'Test' ] '.' \w+ $ | ^ 'test_' \w+ '.' \w+ $ | '.t' $ | '.rakutest' $ }
my @SKIP-DIRS  = <.git node_modules local vendor dist target .precomp build .venv venv>;
#| Prose, pages and data are never tests, even in a folder of tests: a
#| design note in docs/specs/ that names an invariant is not evidence.
my @NOT-TEST-EXT = <md markdown txt rst adoc org html htm pdf json yml yaml toml csv svg png jpg jpeg gif css>;

#| Would test-files count this repository-relative path as a test file?
#| The same rule, for a path that is not on disk yet (a Git tree listing).
sub is-test-path(Str $rel --> Bool) is export {
    my @parts = $rel.split('/');
    return False if @parts > 8;
    return False if so @parts.head(*-1).first({ $_ eq any(@SKIP-DIRS) || $_.starts-with('.') });
    return False if @parts.tail.starts-with('.');
    return False if so @parts.tail.IO.extension.lc eq any(@NOT-TEST-EXT);
    so @parts.head(*-1).first({ $_ eq any(@TEST-DIRS) }) || so(@parts.tail ~~ &test-file-name);
}

#| Every test file under $root, to a sane depth.
sub test-files(IO::Path $root --> List) is export {
    my @found;
    gather-test-files($root, 0, False, @found);
    @found;
}

#| The test files in one directory and under it, added to @found.
sub gather-test-files(IO::Path $dir, Int $depth, Bool $in-tests, @found) {
    return if $depth > 6;
    for (try $dir.dir.sort) // () -> $entry {
        my $name = $entry.basename;
        next if so $name eq any(@SKIP-DIRS);
        # a hidden directory is a tool's, not the project's: .git, an agent's worktrees, .venv
        next if $entry.d && $name.starts-with('.');
        # so(): a junction argument would autothread the call, walking the tree once per name
        gather-test-files($entry, $depth + 1, so($in-tests || $name eq any(@TEST-DIRS)), @found) if $entry.d;
        @found.push: $entry if !$entry.d && is-a-test-file($entry, $in-tests);
    }
}

sub is-a-test-file(IO::Path $entry, Bool $in-tests --> Bool) {
    my $name = $entry.basename;
    return False unless $in-tests || $name ~~ &test-file-name;
    return False if $name.starts-with('.');                    # editor swap files and the like
    return False if so $entry.extension.lc eq any(@NOT-TEST-EXT);
    so $entry.f && $entry.s < 2_000_000;
}

#| Whether $text names invariant $id as a whole name: not as part of a
#| longer one on either side.  A full stop after it ends a sentence.
sub names-identity(Str $text, Str $id --> Bool) is export {
    my $from = 0;
    loop {
        my $at = $text.index($id, $from);
        return False without $at;
        my $before = $at > 0 ?? $text.substr($at - 1, 1) !! '';
        my $after  = $text.substr($at + $id.chars, 2);
        return True unless $before ~~ /^ <[A..Z a..z 0..9 . \-]> $/
            || $after ~~ /^ <[A..Z a..z 0..9 \-]> / || $after ~~ /^ '.' <[A..Z a..z 0..9]> /;
        $from = $at + 1;
    }
}

#| Which project invariants have evidence: returns a hash of
#| identity => 'named' (a reviewed test names it) | 'drafted' (an agent's
#| draft awaiting review) | 'scaffolded' (only the born-red scaffold) |
#| 'none', plus 'files' => identity => the files naming it.
sub evidence-for(IZ4::Intent::Document $doc, IO::Path $root --> Hash) is export {
    my @ids   = $doc.invariants.map(*.id).grep(*.defined);
    my %state = @ids.map({ $_ => 'none' });
    my %files;
    for test-files($root) -> $file {
        my $text = (try $file.slurp) // next;        # unreadable or not UTF-8: not evidence
        my $kind = $text.contains(PLACEHOLDER) ?? 'scaffolded' !! $text.contains(DRAFT-MARK) ?? 'drafted' !! 'named';
        my @named = @ids.grep({ names-identity($text, $_) });
        %files{$_}.push($file.relative($root)) for @named;
        %state{$_} = the-stronger(%state{$_}, $kind) for @named;
    }
    %( :%state, :%files );
}

#| Of two kinds of evidence, the one that says more.
sub the-stronger(Str $a, Str $b --> Str) {
    my %rank = none => 0, scaffolded => 1, drafted => 2, named => 3;
    %rank{$b} > %rank{$a} ?? $b !! $a;
}


sub opening-words(Str $text --> Str) is export {
    $text.lc.words.head(OPENING-WORDS).join(' ');
}

# --------------------------------------------------------------- scaffolds

#| The test language of a repository: from its existing tests first, then
#| from its project files.  Returns a name below, or 'sh' when nothing is
#| recognisable.
#| The language of one test file, from its extension, or Str when the
#| extension says nothing.  .t is Perl's and Raku's alike: the file says
#| which.
sub file-language(IO::Path $f --> Str) is export {
    my %by-ext =
        rakutest => 'raku',
        t        => 'perl',
        go       => 'go',
        py       => 'python',
        rb       => 'ruby',
        rs       => 'rust',
        ts       => 'typescript',
        tsx      => 'typescript',
        js       => 'javascript',
        mjs      => 'javascript';
    my $ext = $f.extension;
    return Str unless %by-ext{$ext}:exists;
    if $ext eq 't' {
        my $head = (try $f.slurp) // '';
        return 'raku' if $head.contains('use v6') || $head.contains('use Test;') && !$head.contains('Test::More');
    }
    %by-ext{$ext};
}

sub detect-language(IO::Path $root --> Str) is export {
    # the project's own test folders speak first: a vendored library's tests
    # under public/ or assets/ do not decide what language the project tests in
    my (%top, %seen);
    for test-files($root) -> $f {
        my $lang = file-language($f) // next;
        %seen{$lang}++;
        %top{$lang}++ if $f.relative($root).split('/').head eq any(@TEST-DIRS);
    }
    return %top.max(*.value).key if %top;
    return %seen.max(*.value).key if %seen;
    return 'raku'       if $root.add('META6.json').e;
    return 'perl'       if $root.add('cpanfile').e || $root.add('Makefile.PL').e || $root.add('dist.ini').e;
    return 'go'         if $root.add('go.mod').e;
    return 'rust'       if $root.add('Cargo.toml').e;
    return 'python'     if $root.add('pyproject.toml').e || $root.add('setup.py').e || $root.add('requirements.txt').e;
    return 'ruby'       if $root.add('Gemfile').e;
    if $root.add('package.json').e {
        return $root.add('tsconfig.json').e ?? 'typescript' !! 'javascript';
    }
    'sh';
}

#| Where a scaffold for one promise goes, per language: (relative path,
#| file text).  Every scaffold names its promise, carries its ALWAYS and
#| its PROTECTS, and fails on PLACEHOLDER until written.
constant LANGUAGES is export = <raku perl go python ruby rust typescript javascript sh>;

#| An identity as a word a programming language accepts in a name.
sub identity-slug(Str $id --> Str) is export { $id.subst(/ <-[a..z 0..9]> /, '_', :g) }

sub scaffold(Str $lang, $inv --> List) is export {
    die "no scaffold for language '$lang'; one of {LANGUAGES.join(', ')}" unless so $lang eq any(LANGUAGES);
    my $id   = $inv.id;
    my $slug = identity-slug($id);
    my $said = $inv.text.subst('"', "'", :g);          # its words, safe between double quotes
    my $why  = $inv.because // "(no PROTECTS yet)";
    my $mark = $lang eq any(<go rust typescript javascript>) ?? '//' !! '#';
    # the promise's name on a line of its own, then its words and what it protects
    my $head = "$mark {$inv.kind} $id\n" ~ comment-lines($mark, $inv.text) ~ "\n" ~ comment-lines($mark, "PROTECTS $why");
    given $lang {
        when 'raku'       { raku-scaffold($id, $head) }
        when 'perl'       { perl-scaffold($id, $head) }
        when 'go'         { go-scaffold($id, $slug, $head) }
        when 'python'     { python-scaffold($id, $slug, $head) }
        when 'ruby'       { ruby-scaffold($id, $slug, $said, $head) }
        when 'rust'       { rust-scaffold($id, $slug, $head) }
        when 'typescript' { script-scaffold($id, 'ts', $said, $head) }
        when 'javascript' { script-scaffold($id, 'js', $said, $head) }
        default           { shell-scaffold($id, $head) }
    }
}

sub raku-scaffold(Str $id, Str $head --> List) {
    "t/$id.rakutest", qq:to/END/;
    $head
    use Test;
    plan 1;
    flunk '$id: {PLACEHOLDER}';
    END
}

sub perl-scaffold(Str $id, Str $head --> List) {
    "t/$id.t", qq:to/END/;
    $head
    use strict;
    use warnings;
    use Test::More tests => 1;
    fail('$id: {PLACEHOLDER}');
    END
}

sub go-scaffold(Str $id, Str $slug, Str $head --> List) {
    "invariants/{$slug}_test.go", qq:to/END/;
    $head
    package invariants

    import "testing"

    func TestInvariant_{$slug}(t *testing.T) \{
    \tt.Fatal("$id: {PLACEHOLDER}")
    \}
    END
}

sub python-scaffold(Str $id, Str $slug, Str $head --> List) {
    "tests/test_$slug.py", qq:to/END/;
    $head
    import pytest


    def test_{$slug}():
        pytest.fail("$id: {PLACEHOLDER}")
    END
}

sub ruby-scaffold(Str $id, Str $slug, Str $said, Str $head --> List) {
    "spec/{$slug}_spec.rb", qq:to/END/;
    $head
    RSpec.describe "$id" do
      it "$said" do
        raise "$id: {PLACEHOLDER}"
      end
    end
    END
}

sub rust-scaffold(Str $id, Str $slug, Str $head --> List) {
    "tests/invariant_$slug.rs", qq:to/END/;
    $head
    #[test]
    fn invariant_{$slug}() \{
        panic!("$id: {PLACEHOLDER}");
    \}
    END
}

#| TypeScript and JavaScript share one scaffold; only the extension differs.
sub script-scaffold(Str $id, Str $ext, Str $said, Str $head --> List) {
    "test/$id.test.$ext", qq:to/END/;
    $head
    test("$id: $said", () => \{
      throw new Error("$id: {PLACEHOLDER}");
    \});
    END
}

sub shell-scaffold(Str $id, Str $head --> List) {
    "t/$id.sh", qq:to/END/;
    #!/bin/sh
    $head
    echo "$id: {PLACEHOLDER}" >&2
    exit 1
    END
}

#| Text as comment lines wrapped at 78 columns.
sub comment-lines(Str $mark, Str $text --> Str) {
    my @lines; my $line = '';
    for $text.words -> $w {
        if $line eq '' { $line = $w }
        elsif $line.chars + 1 + $w.chars <= TEST-COMMENT-WIDTH - $mark.chars { $line ~= ' ' ~ $w }
        else { @lines.push($line); $line = $w }
    }
    @lines.push($line) if $line ne '';
    @lines.map({ "$mark $_" }).join("\n");
}

#| Write scaffolds for the promises that have no evidence (or for @only).
#| Never overwrites.  Returns (path, identity) pairs written.
sub write-scaffolds(IZ4::Intent::Document $doc, IO::Path $root, Str :$lang = detect-language($root), :@only --> List) is export {
    my %e = evidence-for($doc, $root);
    my @done;
    for $doc.invariants -> $inv {
        next without $inv.id;
        next if @only && $inv.id ne any(@only);
        next if %e<state>{$inv.id} ne 'none';
        my ($rel, $text) = scaffold($lang, $inv);
        my $path = $root.add($rel);
        next if $path.e;
        $path.parent.mkdir;
        $path.spurt($text);
        $path.chmod(0o755) if $lang eq 'sh';
        @done.push: ($rel, $inv.id);
    }
    @done;
}

# ------------------------------------------------------------ agent drafts

#| The prompt that asks an agent for a real test.  It gets the promise
#| (WHEN, ALWAYS, PROTECTS), what the system is for, the language and
#| file the test must be, an existing test to match, and the file layout.
#| It must refuse rather than fake: a test that cannot fail is worse than
#| none.
sub draft-prompt($doc, $inv, Str :$lang!, Str :$path!, Str :$example = '', Str :$layout = '' --> Str) is export {
    my $because = $inv.because // '(the owner has not said what it protects yet)';
    my ($heading, $label) = $inv.kind, 'PROTECTS';
    my $promise = "$heading {$inv.id}\nWHEN {$inv.reach // ''}\nALWAYS {$inv.text}\nPROTECTS $because\n\n";
    q:to/END/
    Write one test file for the software in this repository, pinning the
    promise below.  A promise is enduring intent from the project's IZ4
    file: WHEN it applies, what must ALWAYS remain true there, and whose
    what it PROTECTS; the test is evidence that the software keeps it.

    Rules:
    - The test must contain an assertion that would FAIL if ALWAYS
      stopped being true within WHEN.  A test that passes whatever the
      code does is worse than no test: never write one.  Prefer the
      smallest real check over a broad fake one.  PROTECTS says what
      counts as keeping ALWAYS; it adds no duty of its own to test.
    - It must exercise this repository's actual code, in the style of the
      example test given, using the same framework and helpers.  Do not
      invent modules, functions, routes or fixtures that the layout does not
      show; if you must assume one, name the assumption in a comment.
    - Do not create, modify or delete any file: a person decides whether
      this test is written, after reading it.
    END
    ~ qq:to/END/
    - Begin the file with a comment line "$heading <its full name>",
      exactly as the name is given below, then comments quoting its words
      and "$label <what it protects>", in the comment style of the language.
      The name is how the test is found: write it whole, never shortened.
    - If the promise cannot be tested from what you can see - it depends on
      product intent, an external system, or code that is not here - reply
      with exactly one line: CANNOT: <one sentence saying why and what would
      be needed>.
    - Reply with the file content only: no fences, no commentary before or
      after.

    END
    ~ "Language and framework: $lang\nFile to write: $path\n\n"
    ~ "IS FOR WHAT? {$doc.for-what // ''}\nIS FOR WHO? {$doc.for-who // ''}\n\n"
    ~ $promise
    ~ ($example ?? "An existing test in this repository, to match in style:\n=== example begin ===\n$example\n=== example end ===\n\n" !! '')
    ~ ($layout  ?? "File layout:\n$layout\n" !! '');
}

#| Read the agent's reply: a refusal ('CANNOT: ...'), or the file text
#| with any fences and chatter around it removed.  Returns a hash with
#| 'cannot' (the reason) or 'text'.
sub parse-draft(Str $reply --> Hash) is export {
    my $r = $reply.trim;
    with $r.lines.first(*.starts-with('CANNOT:')) { return %( cannot => .subst(/^ 'CANNOT:' \s*/, '').trim ) }
    my @lines = $r.lines;
    if @lines && @lines[0].starts-with('```') {
        @lines.shift;
        @lines.pop while @lines && !@lines[*-1].starts-with('```');
        @lines.pop if @lines && @lines[*-1].starts-with('```');
    }
    my $text = @lines.join("\n").trim;
    return %( cannot => 'the agent returned nothing usable' ) unless $text;
    return %( cannot => 'the agent left the placeholder in; nothing was asserted' ) if $text.contains(PLACEHOLDER);
    %( text => $text ~ "\n" );
}

#| A short example of this repository's existing tests, for the prompt.
sub example-test(IO::Path $root --> Str) is export {
    my @files = test-files($root).grep({ !.slurp.contains(PLACEHOLDER) && !.slurp.contains(DRAFT-MARK) });
    return '' unless @files;
    my $f = @files.sort({ .s }).first({ .s > EXAMPLE-TEST-BYTES }) // @files[0];
    "--- {$f.relative($root)} ---\n" ~ $f.slurp.lines.head(EXAMPLE-TEST-LINES).join("\n");
}

#| The draft as it is written: the review line first, in the language's
#| comment style, so the file is counted as a draft until a person
#| removes it.
sub marked-draft(Str $lang, Str $text --> Str) is export {
    my $mark = $lang eq any(<go rust typescript javascript>) ?? '//' !! '#';
    my @lines = $text.lines;
    my $shebang = @lines && @lines[0].starts-with('#!') ?? @lines.shift ~ "\n" !! '';
    $shebang ~ "$mark {DRAFT-MARK}\n" ~ @lines.join("\n") ~ "\n";
}
