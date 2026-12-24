# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Agents::Machine;

#| The machine interface: the five operations an environment driver
#| calls, as documents.  A driver is whatever knows an agent environment:
#| a multi-harness launcher, a native hook, a Git hook, a CI job, an IDE.
#| None of that knowledge lives here, and nothing here runs a driver: the
#| calls only ever come in.  This module knows only
#| the IZ4: whether one governs a place, what to tell an agent, and what
#| can honestly be said about a proposed action, a change, and a finished
#| piece of work.
#|
#| Every check answers in one vocabulary: pass, warn, block, needs_human.
#| A check never claims more than it established: 'limits' says what it
#| did not look at, and a pass means "nothing here needs a decision",
#| never "this honours the invariants".

use IZ4::Settings;
use IZ4;
use IZ4::Intent::Document;
use IZ4::Git;
use IZ4::Gate;
use IZ4::Agents::Packet;
use IZ4::Gate::Evidence;
use IZ4::Gate::Review;
use IZ4::Intent::Coach;
use IZ4::Intent::Coach::Words;
use IZ4::Agents::Machine::Words;
use IZ4::Words;

constant DISCOVER-SCHEMA is export = 'iz4-discover/2';
constant CONTEXT-SCHEMA  is export = 'iz4-context/1';
constant CHECK-SCHEMA    is export = 'iz4-check/2';
constant DRAFT-SCHEMA    is export = 'iz4-draft/1';

constant PASS        is export = 'pass';
constant WARN        is export = 'warn';
constant BLOCK       is export = 'block';
constant NEEDS-HUMAN is export = 'needs_human';

#| The exit code a result carries: 0 for pass and warn, 2 where a person
#| must decide, 3 for a block.  1 is kept for "the check could not run".
sub result-exit(Str $result --> Int) is export {
    $result eq NEEDS-HUMAN ?? 2 !! $result eq BLOCK ?? 3 !! 0;
}

sub machine-error(Str $message) { X::IZ4.new(:$message).throw }



# ---------------------------------------------------------------- discover

#| Does an IZ4 govern this directory?  Never an error: no IZ4 is an
#| answer.
sub discover(IO::Path $dir = $*CWD --> Hash) is export {
    my $file = find-root($dir);
    my %r =
        schema     => DISCOVER-SCHEMA,
        tool       => "iz4/{VERSION}",
        present    => False,
        file       => Str,
        sha256     => Str,
        valid      => False,
        errors     => [],
        invariants => [],
        format     => Str,
        namespace  => Str;
    return %r without $file;
    my $doc = IZ4::Intent::Document.load($file);
    %r<present> = True;
    %r<file>    = $file.Str;
    %r<sha256>  = sha256-file($file);
    %r<valid>   = $doc.ok;
    %r<errors>  = $doc.errors.map({ "{.line}: {.Str}" }).Array;
    %r<invariants> = effective-list($doc);
    %r<format>     = $doc.form;
    %r<namespace>  = $doc.namespace;
    %r;
}

#| The effective invariants by identity: the foundation in its order
#| (foundation_order; the first is Invariant Zero, humans-first.iz4.you),
#| then the project's own promises, each with the digest of its exact
#| words (iz4-invariant/5).  The identity is an opaque string to whoever
#| reads this: nothing may be inferred from its shape.
sub effective-list(IZ4::Intent::Document $doc --> Array) {
    my @out;
    for (FOUNDATION-CARD) -> %f {
        @out.push: %( id               => %f<id>,
                      foundation       => True,
                      summary          => %f<always>.list[0],
                      reach            => %f<when>,
                      digest           => sha256-text(canonical-card(%f<id>, %f<when>, %f<always>.list, %f<protects>.list)),
                      foundation_order => %f<legacy> );
    }
    my %seen;
    for $doc.invariants.grep(*.id.defined) -> $inv {
        next if %seen{$inv.id}++;
        @out.push: %( id         => $inv.id,
                      foundation => False,
                      summary    => first-sentence($inv.text),
                      |($inv.reach.defined ?? (reach => $inv.reach) !! ()),
                      digest     => invariant-digest-of($inv) );
    }
    @out;
}

sub first-sentence(Str $text --> Str) {
    my $s = $text.words.join(' ');
    my $end = $s.index('. ');
    $s = $s.substr(0, $end + 1) with $end;
    $s.chars > FIRST-SENTENCE ?? $s.substr(0, FIRST-SENTENCE - 3) ~ '...' !! $s;
}

# ----------------------------------------------------------------- context

# What an agent is told before it works, context-instruction(), is in
# IZ4::Agents::Machine::Words with the rest of what drivers are answered.

sub context(IO::Path $iz4 --> Hash) is export {
    my %p = agent-packet($iz4);            # refuses an invalid IZ4
    my $instruction = context-instruction().trim-trailing;
    my $effective = %p<effective>.trim-trailing;
    %(
        schema      => CONTEXT-SCHEMA,
        tool        => "iz4/{VERSION}",
        file        => %p<file>,
        sha256      => %p<sha256>,
        instruction => $instruction,
        effective   => $effective,
        text        => the-context($instruction, $effective),
        note        => phrase('machine.the-context-proves-nothing'),
    );
}

# ------------------------------------------------------------------ checks

sub result-doc(Str $check, Str $result, Str $reason, IO::Path $iz4?, :@invariants, :%evidence, :$proposed, Str :$limits = '' --> Hash) {
    %(
        schema                    => CHECK-SCHEMA,
        tool                      => "iz4/{VERSION}",
        check                     => $check,
        result                    => $result,
        reason                    => $reason,
        invariants_considered     => @invariants.map(*.Str).unique.sort.Array,
        evidence                  => %evidence,
        proposed_invariant_change => $proposed,
        iz4                       => ($iz4.defined ?? %( file => $iz4.Str, sha256 => sha256-file($iz4) ) !! %( file => Str, sha256 => Str )),
        limits                    => $limits,
        exit_code                 => result-exit($result),
    );
}

# ---- action

my constant MUTATING = set <write edit create delete remove move rename append replace truncate overwrite>;

#| A path as the repository names it: relative to the root, forward
#| slashes, no leading ./
sub rel-to(IO::Path $root, Str $target --> Str) {
    return '' if $target eq '';
    my $p = $target.IO.is-absolute ?? $target.IO !! $root.add($target);
    my $abs = $p.absolute.IO.cleanup.Str;
    my $base = $root.absolute.IO.cleanup.Str;
    return $abs.substr($base.chars + 1) if $abs.starts-with($base ~ '/');
    $target.subst(/^ './'/, '');
}

sub is-iz4-path(Str $rel --> Bool) { $rel eq ROOT-NAME || $rel.ends-with('/' ~ ROOT-NAME) || $rel.lc.ends-with('.iz4') }

#| Whether a shell command changes or removes an IZ4 file by name.  Only
#| the plain cases a person would recognise: a mutating command, or a
#| redirection, aimed at the file.  A command that merely reads it is not
#| one.
sub command-mutates-iz4(Str $command --> Bool) {
    my $c = ' ' ~ $command ~ ' ';
    return False unless $c ~~ / <!after <[\w.\-/]>> [ <[\w.\-/]>* '/' ]? 'IZ4' <!before <[\w.\-]>> / || $c ~~ /:i '.iz4' <!before \w> /;
    so $c ~~ / <!after \w> [ 'rm' | 'mv' | 'cp' | 'sed' \s+ '-i' | 'tee' | 'truncate' | 'dd' | 'chmod' | 'git' \s+ [ 'rm' | 'mv' | 'checkout' | 'restore' ] ] <!before \w> /
        || so $c ~~ / '>' '>'? \s* <-[\s;|&]>* 'IZ4' /;
}

#| Everything textual in an action, for finding the invariants whose own
#| words turn up in it.
sub action-text(%action --> Str) {
    <parameters context resource recipient>.map({ |text-inside(%action{$_}) }).join("\n");
}

#| Every piece of text in a value, however it is nested.
sub text-inside($value --> List) {
    given $value {
        when Str         { ($value,) }
        when Associative { $value.values.map({ |text-inside($_) }).List }
        when Positional  { $value.list.map({ |text-inside($_) }).List }
        default          { $value.defined ?? ($value.Str,) !! () }
    }
}

#| What can be said, before it happens, about one consequential action.
#| The action is generic so it serves any kind of agent: operation (write,
#| delete, execute, send, ...), target (a path or resource), and optional
#| parameters, resource, repository, recipient and context.
sub check-action(%action, IO::Path :$dir = $*CWD --> Hash) is export {
    my $iz4 = find-root($dir);
    without $iz4 {
        return result-doc('action', PASS, phrase('machine.no-iz4-governs-this'), :evidence(%( rule => 'none' )), :limits(phrase('machine.nothing-was-checked')));
    }
    my $doc       = IZ4::Intent::Document.load($iz4);
    my $operation = (%action<operation> // '').Str.lc;
    my $rel       = rel-to($iz4.parent, (%action<target> // '').Str);
    my $mutates   = $operation ∈ MUTATING;
    it-changes-the-iz4(%action, $iz4, $doc, :$operation, :$rel, :$mutates)
        // it-changes-a-protecting-test($iz4, $doc, :$operation, :$rel, :$mutates)
        // nothing-to-decide(%action, $iz4, $doc, :$operation, :$rel);
}

#| Whether an action writes the IZ4: an edit to the file itself, or a
#| command that rewrites it.
sub changes-the-iz4(Str $rel, Str $command, Bool :$mutates --> Bool) {
    return True if $mutates and is-iz4-path($rel);
    return False if $command eq '';
    command-mutates-iz4($command);
}

#| 1. The IZ4 itself is about to change: that is a person's to agree to.
sub it-changes-the-iz4(%action, IO::Path $iz4, IZ4::Intent::Document $doc, Str :$operation, Str :$rel, Bool :$mutates) {
    my $command = ((%action<parameters> // %())<command> // '').Str;
    return Nil unless changes-the-iz4($rel, $command, :$mutates);
    my $what = is-iz4-path($rel) ?? $rel !! ROOT-NAME;
    result-doc('action', NEEDS-HUMAN,
        phrase('machine.it-changes-the-intent', what => $what),
        $iz4, :invariants($doc.invariants.map(*.id).grep(*.defined)),
        :evidence(%( rule => 'iz4-file', operation => $operation, target => $what )),
        :proposed(%(
            kind       => 'edit',
            target     => $what,
            summary    => phrase('machine.the-action-would', operation => $operation, what => $what),
            agree_with => phrase('machine.agree-once-it-exists'),
        )),
        :limits(phrase('machine.the-content-was-not-examined')));
}

#| 2. A test that names an invariant is about to change.
sub it-changes-a-protecting-test(IO::Path $iz4, IZ4::Intent::Document $doc, Str :$operation, Str :$rel, Bool :$mutates) {
    return Nil unless $mutates;
    return Nil if $rel eq '';
    my %evidence = evidence-for($doc, $iz4.parent);
    my @protects = %evidence<files>.pairs.grep({ .value.map(*.Str).grep($rel) }).map(*.key).sort;
    return Nil unless @protects;
    result-doc('action', WARN,
        it-is-a-protecting-test($rel, @protects),
        $iz4, :invariants(@protects),
        :evidence(%( rule => 'protecting-test', operation => $operation, target => $rel )),
        :limits(phrase('machine.weakening-was-not-examined')));
}

#| 3. Nothing to decide: name the invariants whose words turn up.
sub nothing-to-decide(%action, IO::Path $iz4, IZ4::Intent::Document $doc, Str :$operation, Str :$rel --> Hash) {
    my $text = action-text(%action);
    my @touched = $text.trim ?? touched-invariants($doc, "+++ b/$rel\n" ~ $text.lines.map({ "+$_" }).join("\n")) !! ();
    result-doc('action', PASS, phrase('machine.nothing-to-decide'),
        $iz4, :invariants(@touched.map(*<id>).grep(*.defined)),
        :evidence(%( rule      => 'none',
                     operation => $operation,
                     target    => $rel,
                     touched   => @touched.map({ %( id => .<id>, terms => .<terms>.Array ) }).Array )),
        :limits(phrase('machine.honouring-was-not-assessed')));
}

# ---- change

#| The working directory as a tree, through a throwaway index: the
#| caller's index, HEAD and branches are untouched, nothing is staged and
#| nothing is committed.
sub worktree-tree(IO::Path $root --> Str) is export {
    my $index = $*TMPDIR.add("iz4-index-{$*PID}-{(^1_000_000).pick}").Str;
    LEAVE { try $index.IO.unlink }
    my %env = %*ENV, GIT_INDEX_FILE => $index;
    my sub gi(*@args) {
        my $p = run 'git', '-C', $root.Str, |@args, :out, :err, :%env;
        my $out = $p.out.slurp(:close); my $err = $p.err.slurp(:close);
        ($p.exitcode, $out, $err);
    }
    my ($rc, $out, $err) = gi('rev-parse', '--verify', '--quiet', 'HEAD');
    if $rc == 0 {
        ($rc, $out, $err) = gi('read-tree', 'HEAD');
        machine-error(phrase('machine.the-working-directory-unread', why => $err.trim.lines.head // 'git read-tree failed')) if $rc != 0;
    }
    ($rc, $out, $err) = gi('add', '-A', '.');
    machine-error(phrase('machine.the-working-directory-unread', why => $err.trim.lines.head // 'git add failed')) if $rc != 0;
    ($rc, $out, $err) = gi('write-tree');
    machine-error(phrase('machine.the-working-directory-unwritten', why => $err.trim.lines.head // 'git write-tree failed')) if $rc != 0;
    $out.trim;
}

#| A driver's baseline says where a turn began, which is what the turn
#| answers for.  What is protected follows the history instead.  From a
#| baseline that is a commit's tree, each later commit is settled when it
#| needed no agreement or carries a valid one, and the walk stops at the
#| first that does not, so an unagreed change is never walked past.  Returns
#| the tree to measure from and what was settled.  A baseline that is no
#| commit's tree is measured as given.
sub settled-base(IO::Path $root, Str $base, IO::Path :$approval-file, IO::Path :$approvers --> List) {
    my $anchor = $root.add(ROOT-NAME);
    my ($rc, $out, $) = git($anchor, 'rev-parse', '--verify', '--quiet', $base ~ '^{tree}');
    return ($base, ()) if $rc != 0;
    my $tree = $out.trim;
    ($rc, $out, $) = git($anchor, 'log', '--first-parent', '-n', SETTLE-LIMIT.Str, '--format=%H %T', 'HEAD');
    return ($base, ()) if $rc != 0;
    my @log = $out.lines.map(*.words.List).List;
    my $at = @log.first({ .[1] eq $tree }, :k) // return ($base, ());
    my $from = $tree;
    my @settled;
    for @log.head($at).reverse -> ($commit, $commit-tree) {
        my ($prc, $parent, $) = git($anchor, 'rev-parse', '--verify', '--quiet', $commit ~ '^1');
        last if $prc != 0;
        my %g = run-gate($root, :candidate($commit), :base($parent.trim), :enforce, :!checks, :$approval-file, :$approvers);
        my $status = (%g<approval> // {})<status> // '';
        last unless $status eq 'valid' | 'not-needed';
        last if %g<outcome> eq 'blocked';
        @settled.push: %( :$commit, approval => $status, outcome => %g<outcome>, changes => %g<changes> );
        $from = $commit-tree;
    }
    ($from, @settled.List);
}

#| Run the gate over the selection and return its own document.
sub gate-for(IO::Path $root, Bool :$staged, Bool :$worktree, Str :$base, Str :$candidate, Bool :$checks = True,
             Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd, IO::Path :$approval-file, IO::Path :$approvers, Bool :$settle = False --> Hash) {
    return gate-for-the-worktree($root, :$base, :$checks, :$timeout, :$check-cmd, :$approval-file, :$approvers, :$settle) if $worktree;
    run-gate($root, :staged(!$candidate.defined), :$base, :$candidate, :enforce, :$checks, :$timeout,
             :$check-cmd, :$approval-file, :$approvers);
}

#| The working directory as it stands, judged as a tree.  With :settle, what
#| was already agreed since the base is taken as settled first.
sub gate-for-the-worktree(IO::Path $root, Str :$base, Bool :$checks, Int :$timeout, Str :$check-cmd,
                          IO::Path :$approval-file, IO::Path :$approvers, Bool :$settle --> Hash) {
    my $tree = worktree-tree($root);
    my ($rc) = git($root.add(ROOT-NAME), 'rev-parse', '--verify', '--quiet', 'HEAD');
    my ($from, $settled) = $settle && $base.defined && $base ne 'none'
        ?? settled-base($root, $base, :$approval-file, :$approvers)
        !! ($base, ());
    my %r = run-gate($root, :candidate($tree), :base($from // ($rc == 0 ?? 'HEAD' !! 'none')), :enforce, :$checks, :$timeout,
                     :$check-cmd, :$approval-file, :$approvers);
    if $settle and $base.defined { %r<turn_base> = $base; %r<settled> = @$settled.Array }
    # A tree has no parent, so the agreement must name its base.
    my $base-ref = %r<base_ref> eq 'none' ?? 'none' !! %r<base_ref>;
    %r<next> = %r<next>.map({ .starts-with('iz4 approve --candidate=') && !.contains('--base=')
        ?? .subst("--candidate=$tree", "--candidate=$tree --base=$base-ref") !! $_ }).List;
    %r<candidate_ref> = 'worktree';
    %r<selection>     = 'worktree';
    %r;
}

my %OUTCOME-RESULT = 'pass' => PASS, 'agreement-required' => NEEDS-HUMAN, 'blocked' => BLOCK, 'unassessed' => WARN;

#| Does this change alter what the project commits to?  The gate decides;
#| this says it in the check vocabulary and keeps the gate's document as
#| the evidence.
sub check-change(IO::Path $root, *%opts --> Hash) is export {
    my %g = gate-for($root, |%opts);
    my $iz4 = $root.add(ROOT-NAME);
    my $result = %OUTCOME-RESULT{%g<outcome>} // machine-error(phrase('machine.the-gate-answered', outcome => %g<outcome>));
    my @inv = |@(%g<changes> // []).map({ $_<id> }).grep(*.defined),
              |@(%g<protections> // []).map({ $_<id> }).grep(*.defined),
              |@(%g<checks> // []).map({ |@($_<invariants> // []) }).grep(*.defined),
              |@(%g<touches> // []).map({ $_ ~~ Associative ?? $_<id> !! $_ }).grep(*.defined);
    my $reason = do given $result {
        when PASS        { phrase('machine.no-commitment-changes') }
        when NEEDS-HUMAN { phrase('machine.a-person-must-agree') }
        when BLOCK       { no-agreement-can-lift(block-detail(%g) || phrase('machine.see-the-gate-document')) }
        default          { not-fully-assessed(@(%g<notes> // []).join('; ') || phrase('machine.a-check-did-not-run')) }
    };
    my $proposed = Any;
    if $result eq NEEDS-HUMAN {
        $proposed = %(
            kind            => 'change',
            summary         => phrase('machine.changes-counted', commitments => @(%g<changes> // []).elems, protections => @(%g<protections> // []).elems),
            changes         => @(%g<changes> // []).Array,
            protections     => @(%g<protections> // []).Array,
            proposal_digest => %g<proposal_digest>,
            candidate       => %g<candidate>,
            agree_with      => (@(%g<next> // []).first(*.starts-with('iz4 approve')) // "iz4 approve --candidate={%g<candidate>}"),
        );
    }
    result-doc('change', $result, $reason, ($iz4.f ?? $iz4 !! IO::Path), :invariants(@inv),
        :evidence(%( gate => %g )), :$proposed,
        :limits(phrase('machine.what-a-change-check-covers')));
}

sub block-detail(%g --> Str) {
    my @d;
    @d.push(phrase('machine.a-test-failed', file => .<file>)) for @(%g<checks> // []).grep({ (.<outcome> // '') eq 'failed' });
    @d.push(.<kind> ~ (.<id>.defined ?? " ({.<id>})" !! '')) for @(%g<changes> // []).grep({ (.<kind> // '') eq any(<invalid reused-name format-regressed foundation>) });
    @d.join('; ');
}

# ---- verify

my %RANK = PASS, 0, 'not_checked', 0, WARN, 1, NEEDS-HUMAN, 2, BLOCK, 3;

#| What can be established about finished work: the IZ4 is well formed,
#| and the change alters no commitment without agreement.  When the
#| driver hands over the agent's last words (:summary, a file of plain
#| text), any invariant they say may be broken is passed on as a warning.
#| Silence about invariants is owed nothing and claims nothing.  Each part
#| says what it found; a part that was not run says so and is never
#| counted as a pass.
sub verify(IO::Path $root, Str :$summary, *%opts --> Hash) is export {
    my $iz4 = $root.add(ROOT-NAME);
    my $doc = IZ4::Intent::Document.load($iz4);
    my ($checked, $why-unchecked) = the-change-checked($root, $doc, %opts);
    my %change = %$checked;
    my @broken = what-the-work-says-may-be-broken($summary);
    my @parts;
    @parts.push: structure-part($doc);
    @parts.push: change-part(%change, $why-unchecked);
    @parts.push: report-part($summary, @broken);

    my $worst = @parts.map(*<result>).max({ %RANK{$_} // 0 });
    $worst = PASS if $worst eq 'not_checked';
    my $reason = $worst eq PASS
        ?? held-words($doc, %change)
        !! @parts.grep({ .<result> eq $worst }).map(*<detail>).join('; ');
    my %evidence = parts => @parts.Array, report => %( broken => @broken.map(*<line>).Array );
    %evidence<gate> = %change<evidence><gate> if %change;
    my @considered = %change ?? @(%change<invariants_considered>) !! ();
    result-doc('verify', $worst, $reason, ($iz4.f ?? $iz4 !! IO::Path), :invariants(@considered), :%evidence, :proposed(%change<proposed_invariant_change>),
        :limits(phrase('machine.what-verify-cannot-say')));
}

#| The change, checked: its result document, or nothing and why there is none.
sub the-change-checked(IO::Path $root, IZ4::Intent::Document $doc, %opts --> List) {
    return (%(), phrase('machine.not-checked-invalid')) unless $doc.ok;
    my %change;
    my $failure = Nil;
    try { %change = check-change($root, :settle, |%opts); CATCH { default { $failure = $_ } } }
    $failure.defined ?? (%(), phrase('machine.could-not-be-checked', why => $failure.message)) !! (%change, '');
}

#| The agent's last words: plain text in a file (--summary).  Where a
#| harness keeps a transcript, and which part of it is the final answer,
#| is the driver's knowledge, not this module's.
sub what-the-work-says-may-be-broken(Str $summary --> List) {
    return () without $summary;
    machine-error(phrase('machine.no-summary-file', summary => $summary)) unless $summary.IO.f;
    report-broken($summary.IO.slurp).List;
}

sub structure-part(IZ4::Intent::Document $doc --> Hash) {
    return %( part => 'structure', result => PASS, detail => phrase('machine.the-iz4-is-well-formed') ) if $doc.ok;
    %( part => 'structure', result => BLOCK, detail => the-iz4-is-invalid($doc.errors.map({ "{.line}: {.Str}" }).join('; ')) );
}

sub change-part(%change, Str $why-unchecked --> Hash) {
    return %( part => 'change', result => 'not_checked', detail => $why-unchecked ) if $why-unchecked;
    %( part => 'change', result => %change<result>, detail => %change<reason> );
}

sub report-part(Str $summary, @broken --> Hash) {
    return %( part => 'report', result => 'not_checked', detail => phrase('machine.last-words-not-given') ) without $summary;
    return %( part => 'report', result => WARN, detail => the-work-says-may-be-broken(@broken.map(*<name>)) ) if @broken;
    %( part => 'report', result => PASS, detail => phrase('machine.the-work-says-none') );
}

sub checks-by-invariant(%change --> Hash) {
    my %by;
    for @((%change<evidence><gate> // {})<checks> // []) -> %c { %by{$_}.push(%c) for |(%c<invariants> // ()) }
    %by;
}

#| What a pass says: not that nothing stopped it, but what held.  A pass
#| means the foundation is word for word; each of the project's own
#| invariants counts as held when every test naming it passed in this
#| run.  The line names only what held, never a gap the person cannot act
#| on right then: an invariant no test names is left to the limits field
#| and to status, never claimed.  When all of them held, the line says so
#| plainly: that is the moment worth marking.
sub held-words(IZ4::Intent::Document $doc, %change --> Str) {
    my %by = checks-by-invariant(%change);
    my @own  = $doc.ok ?? $doc.invariants.grep(*.id.defined) !! ();
    my $held = +@own.grep({ %by{.id} && %by{.id}.map(*<outcome>).all eq 'passed' });
    my $n = +@own;
    return phrase('machine.the-foundation-held') unless $n;
    return all-held-by-their-tests($n) if $held == $n;
    return phrase('machine.the-foundation-held') unless $held;
    phrase('machine.some-held', held => $held, n => $n);
}

#| The invariants an agent's words say may be broken, each as its name
#| and the line that says so: '✕ NAME may be broken: ...' (or 'x' where
#| the locale has no glyphs), or a line that calls one conflicting.
#| Recognised by what the line says; that it says so is not proof.
sub report-broken(Str $text --> List) is export {
    my @out;
    for $text.lines -> $l {
        my $name;
        if $l ~~ /^ \s* ['-' \s*]? ['✕' | 'x' | 'X'] \s+ (<[\w.-]>+ '.' <[\w.-]>+) \s+ 'may be broken' / { $name = ~$0 }
        elsif $l ~~ /:i^ \s* ['-' \s*]? 'Invariant' \s+ (<[\w.-]>+ '.' <[\w.-]>+) \s* ':' \s* 'conflicting' / { $name = ~$0 }
        @out.push(%( name => $name, line => $l.trim )) with $name;
    }
    @out.List;
}

# ----------------------------------------------------------------- people

#| A check, for a person reading a terminal.
sub check-lines(%r --> List) is export {
    my @l = phrase('machine.check-result-line', check => %r<check>, result => %r<result>), phrase('machine.reason-line', reason => %r<reason>);
    @l.push(considered-line(%r<invariants_considered>)) if %r<invariants_considered>;
    for @(%r<evidence><parts> // []) { @l.push(phrase('machine.part-line', part => .<part>, result => .<result>, detail => .<detail>)) }
    with %r<proposed_invariant_change> {
        @l.push(phrase('machine.a-person-must-decide', summary => .<summary>));
        @l.push(phrase('machine.to-agree', how => .<agree_with>)) if .<agree_with>;
    }
    @l.push(phrase('machine.not-established', limits => %r<limits>)) if %r<limits>;
    @l;
}


# ------------------------------------------------------------ drafting
# What a page that is not a terminal needs to help a person write a
# promise: the three questions (WHEN, ALWAYS, PROTECTS), and a stateless
# check of an answer.  The check only raises questions.  It never refuses,
# never rewrites a word, and a person decides what goes into the file.
# In the iz4-draft/1 documents the first question keeps the id 'where'
# and the label WHERE it had under the earlier clauses form: a page
# shows it as the card's WHEN.

#| The three questions, in order, with what each is for.
sub draft-questions(--> Hash) is export {
    %(
        schema      => DRAFT-SCHEMA,
        tool        => "iz4/{VERSION}",
        kind        => 'questions',
        questions   => [
            %( id        => 'where',
               clause    => 'WHERE',
               prompt    => phrase('coach.reach-question'),
               required  => True,
               max_words => DRAFT-REACH-WORDS,
               help      => phrase('machine.when-help') ),
            %( id        => 'always',
               clause    => 'ALWAYS',
               prompt    => phrase('coach.always-question'),
               required  => True,
               max_words => DRAFT-WORDS,
               help      => phrase('machine.always-help-start') ~ phrase('coach.rewrite-test') ),
            %( id        => 'protects',
               clause    => 'PROTECTS',
               prompt    => protects-question(),
               required  => True,
               max_words => DRAFT-BECAUSE-WORDS,
               help      => phrase('machine.protects-help-start') ~ phrase('coach.nothing-protected') ),
        ],
        golden_test => phrase('coach.golden-test'),
        note        => phrase('machine.a-person-decides'),
    );
}

#| Questions about a draft, never a verdict.  Each finding names its field
#| ('clause', in the document's word), a code, a level ('ask': worth an
#| answer before accepting it; 'note': worth a second look) and a message
#| in plain words.  ok is True when nothing is left to ask, which is not
#| the same as the invariant being right.
sub draft-check(Str :$reach = '', Str :$rule = '', Str :$because = '' --> Hash) is export {
    my ($when, $always, $protects) = $reach.trim, $rule.trim, $because.trim;
    my @findings = |questions-about-when($when), |questions-about-always($always), |questions-about-protects($protects, $always);
    my %r =
        schema   => DRAFT-SCHEMA,
        tool     => "iz4/{VERSION}",
        kind     => 'check',
        clauses  => %( where => $when, always => $always, protects => $protects ),
        findings => @findings.Array,
        ok       => !@findings.first({ .<level> eq 'ask' }),
        note     => phrase('machine.questions-not-a-verdict');
    return %r if $when eq '';
    return %r if $always eq '';
    %r<reads> = how-it-reads($when, $always, $protects);
    %r<lines> = card-lines('PROMISE', 'name', $when, ($always,), ($protects,), CHANGE-FREE).Array;
    %r;
}

sub finding(Str $clause, Str $code, Str $level, Str $message --> Hash) { %( :$clause, :$code, :$level, :$message ) }

sub questions-about-when(Str $when --> List) {
    return (finding('WHERE', 'empty', 'ask', phrase('coach.reach-question')),) if $when eq '';
    return (finding('WHERE', 'vague', 'ask', phrase('coach.which-situations-exactly')),)
        if vague-reach($when);
    return (finding('WHERE', 'long', 'note', phrase('machine.too-many-words', words => draft-words($when), field => 'WHEN', limit => DRAFT-REACH-WORDS)),)
        if too-long($when, DRAFT-REACH-WORDS);
    ();
}

sub questions-about-always(Str $always --> List) {
    return (finding('ALWAYS', 'empty', 'ask', phrase('coach.always-question')),) if $always eq '';
    my @findings;
    @findings.push($_) with what-it-reads-as($always);
    @findings.push: finding('ALWAYS', 'long', 'note', phrase('machine.too-many-words', words => draft-words($always), field => 'ALWAYS', limit => DRAFT-WORDS)) if too-long($always);
    @findings.push: finding('ALWAYS', 'pressure', 'note', phrase('machine.a-loophole'))
        if $always ~~ /:i <|w> [ 'even when' | 'even if' | 'unless' ] <|w> /;
    @findings.List;
}

#| The question to ask when ALWAYS reads as something other than enduring
#| intent; nothing when it reads as a candidate.
sub what-it-reads-as(Str $always) {
    my %found  = assess-candidate($always);
    my $signal = %found<signal>;
    given %found<kind> {
        when 'task'           { finding('ALWAYS', 'task', 'ask', phrase('machine.reads-like-work') ~ phrase('coach.rewrite-test')) }
        when 'mechanism'      { finding('ALWAYS', 'mechanism', 'ask', phrase('machine.sounds-like-today', signal => $signal)) }
        when 'implementation' { finding('ALWAYS', 'implementation', 'ask', phrase('machine.sounds-like-an-implementation', signal => $signal)) }
        when 'requirement'    { finding('ALWAYS', 'requirement', 'ask', phrase('machine.reads-like-a-requirement', signal => $signal)) }
        when 'vague'          { finding('ALWAYS', 'vague', 'ask', phrase('coach.say-a-little-more')) }
        default               { Nil }
    }
}

sub questions-about-protects(Str $protects, Str $always --> List) {
    return (finding('PROTECTS', 'empty', 'ask', protects-question() ~ ' ' ~ phrase('coach.nothing-protected')),) if $protects eq '';
    my @findings;
    @findings.push: finding('PROTECTS', 'circular', 'ask', phrase('coach.that-restates-always'))
        if $always ne '' and assess-because($always, $protects) eq 'circular';
    @findings.push: finding('PROTECTS', 'condition', 'ask', phrase('machine.no-condition-in-protects'))
        if $protects ~~ /:i ^ [ 'unless' | 'except' | 'only if' | 'only when' | 'provided' ] <|w> /;
    @findings.push: finding('PROTECTS', 'long', 'note', phrase('machine.too-many-words', words => draft-words($protects), field => 'PROTECTS', limit => DRAFT-BECAUSE-WORDS))
        if too-long($protects, DRAFT-BECAUSE-WORDS);
    @findings.push: finding('PROTECTS', 'sentence', 'note', phrase('machine.protects-is-whose-what'))
        if $protects ~~ /:i ^ [ 'because' | 'so that' | 'it ' | 'this ' | 'we ' | 'the system ' ] / or $protects ~~ / <|w> [ 'must' | 'should' | 'never' | 'always' ] <|w> /;
    @findings.List;
}
