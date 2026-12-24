# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 approve: a person's yes to a change of intent, one question at a
# time, each shown with what changed.
unit module IZ4::Command::Approve;

use IZ4::Settings;
use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::Gate;
use IZ4::CLI::Help;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::CLI::Repository;
use IZ4::Command::Settle;
use IZ4::Command::Approve::Words;
use IZ4::Words;

sub approve-command(Str :$base, Str :$candidate, Str :$sign, Str :$by, Str :$out, Str :$note = '', Str :$file, Bool :$resolved = False --> Int) is export {
    my $root = gate-root($file);
    user-error(phrase('approve.sign-needs-by')) if $sign.defined and not $by.defined;
    head('approve', what-is-approved($candidate)) unless $resolved;

    # the checks run here too: a person is only ever shown a proposal for a tree that is not blocked,
    # with the same command the gate runs a linked test with, so both see the same result
    my %gate = run-gate($root, :staged(!$candidate.defined), :$base, :$candidate,
                        :check-cmd(check-command-for($root.add(ROOT-NAME), %*ENV<IZ4_CHECK_CMD> // Str)),
                        :progress($resolved ?? Callable !! check-progress()));
    if %gate<outcome> eq 'blocked' {
        # An invariant whose test fails is not a wall: it is a question for the
        # person, and they can answer it here.  Anything else blocked is shown.
        my $a-person-can-settle-it = only-failing-tests-block(%gate) && person-here() && !$candidate.defined && !$resolved;
        return say-it-is-blocked(%gate) unless $a-person-can-settle-it;
        return %EXIT-CODE<blocked> unless settle-failed($root, failed-checks(%gate));
        return approve-command(:$base, :$candidate, :$sign, :$by, :$out, :$note, :$file, :resolved);
    }
    return say-nothing-needs-agreement(%gate) unless needs-agreement(what-is-proposed(%gate));

    # one thing at a time: each change is its own small question, shown with what changed
    my @items = approve-items(%gate);
    say "$_\n" with behind-main($root, $candidate);
    return say-it-takes-a-person($root, %gate, @items) unless person-here();

    # who signs, found for them: said outright, last time's, or the key of theirs the gate here already trusts
    my %signer = $sign.defined ?? %( key => home-path($sign), by => $by, found => 'as you said' ) !! find-signer($root);
    user-error(phrase('approve.no-key-at', key => %signer<key>)) if %signer and not %signer<key>.f;

    return %EXIT-CODE<agreement-required> unless the-person-says-yes-to-each($root, %gate, @items);
    record-the-yes($root, %gate, %signer, :$by, :$out, :$note);
}

sub what-is-proposed(%gate --> Hash) is export { %( changes => %gate<changes>, protections => %gate<protections> ) }

sub failed-checks(%gate --> List) is export { %gate<checks>.grep({ .<outcome> eq 'failed' }).List }

#| Whether the only thing in the way is a test that fails, which a person
#| can answer; a broken file or foundation is not theirs to agree away.
sub only-failing-tests-block(%gate --> Bool) is export {
    so failed-checks(%gate) && !%gate<changes>.grep({ .<kind> eq any(<invalid foundation reused-name format-regressed>) });
}

# ------------------------------------------------------------ nothing to ask

sub say-it-is-blocked(%gate --> Int) {
    say "  $_" for proposal-lines(what-is-proposed(%gate));
    say it-failed($_) for failed-checks(%gate);
    say only-failing-tests-block(%gate) ?? phrase('approve.an-invariant-no-longer-holds') !! phrase('approve.a-finding-is-not-a-proposal');
    %EXIT-CODE<blocked>;
}

sub say-nothing-needs-agreement(%gate --> Int) {
    say nothing-needs-agreement(%gate<candidate>);
    return 0 unless %gate<unstaged>;
    # the staged tree is what an approval binds to: an edit that is not in it was not looked at
    say pretty(phrase('approve.not-judged-yet', unstaged => unstaged-words(%gate<unstaged>.List)));
    say '';
    say pretty(add-them-and-approve(%gate<unstaged>.list));
    0;
}

#| No person is at the terminal: the change is listed, so whoever relays
#| the ask can say what it is, and nothing is recorded.
sub say-it-takes-a-person(IO::Path $root, %gate, @items --> Int) {
    say phrase('approve.this-change-alters');
    for @items -> %item { say "  $_" for approve-item-lines($root, %gate, %item) }
    say '';
    say phrase('approve.it-needs-a-person');
    say phrase('approve.nothing-was-recorded');
    %EXIT-CODE<agreement-required>;
}

# ------------------------------------------------------------ what is asked

#| What a person is asked about, one thing at a time.  A change to the IZ4
#| is one question each.  A test that protects several promises and changed
#| once is one question, not one for each promise it names: the same change
#| asked three times teaches a person to say yes without reading.
sub approve-items(%gate --> List) is export {
    my @items = |%gate<changes>.map({ %( changes => ($_,), protections => (), files => (ROOT-NAME,), question => phrase('approve.is-that-right') ) });
    @items.push: one-question-for($_) for changed-once(%gate<protections>);
    @items.List;
}

#| The changed protections in groups: the same kind of change to the same
#| files is one group, in the order first met.
sub changed-once(@protections --> List) {
    my %group;
    my @order;
    for @protections -> %protection {
        my $key = (%protection<kind>, |(%protection<files> // ())).join("\0");
        unless %group{$key}:exists { %group{$key} = []; @order.push: $key }
        %group{$key}.push: %protection;
    }
    @order.map({ %group{$_}.List }).List;
}

sub one-question-for(@protections --> Hash) {
    my %first     = @protections[0];
    my $rewritten = %first<kind> eq 'protection-rewritten';
    %( changes     => (),
       protections => @protections.List,
       files       => (%first<files> // ()).List,
       question    => $rewritten ?? does-it-still-protect(+@protections) !! phrase('approve.is-that-right') );
}

#| One item in words, and under a changed test the lines that changed in
#| it: a person agreeing to a change is shown the change.
sub approve-item-lines(IO::Path $root, %gate, %item --> List) is export {
    my @protections = |%item<protections>;
    my @lines = @protections > 1 ?? one-test-for-several-promises(@protections) !! proposal-lines(%item);
    return @lines.List unless @protections;
    @lines.append: what-changed-in($root, %gate, $_) for |%item<files>;
    @lines.List;
}

sub one-test-for-several-promises(@protections --> List) {
    my %first  = @protections[0];
    my $detail = %first<detail>.subst(%first<id>, 'each of them');
    (phrase('approve.several-promises', promises => +@protections, kind => %first<kind>.subst('protection-', ''), detail => $detail),
     |@protections.map({ "  {.<id>}" })).List;
}

#| The lines that changed in one file: the first eight, each cut to fit a
#| row, and how many more there are.
sub what-changed-in(IO::Path $root, %gate, $file --> List) {
    my @changed = changed-lines($root, %gate<base>, %gate<candidate>, $file);
    return () unless @changed;
    my @shown = @changed.head(CHANGED-LINES-SHOWN);
    my $more  = @changed - @shown;
    (phrase('approve.what-changed-heading', file => $file),
     |@shown.map({ '  ' ~ (.chars > CHANGED-LINE ?? .substr(0, CHANGED-LINE - 3) ~ '...' !! $_) }),
     |(and-more-lines($more) if $more)).List;
}

# ------------------------------------------------------------ the asking

#| Each item is shown and asked about.  True only when every one got a
#| yes; a no, or no answer, stops there and nothing is recorded.
sub the-person-says-yes-to-each(IO::Path $root, %gate, @items --> Bool) {
    say the-change-in-ways(+@items);
    for @items.kv -> $i, %item {
        say '';
        say phrase('approve.one-of', i => $i + 1, items => +@items) if @items > 1;
        say "  $_" for approve-item-lines($root, %gate, %item);
        my $yes = the-answer-about($root, %gate, %item);
        next if $yes;
        say '';
        say nothing-agreed($yes.defined);
        return False;
    }
    True;
}

#| Yes, no, or undefined for no answer.  s shows the whole change, as Git
#| has it, and asks the same question again; three unclear answers end it.
sub the-answer-about(IO::Path $root, %gate, %item, Int :$tries = 0) {
    my $said = ask(with-the-answers(%item<question>));
    return Bool without $said;                         # end of input: no answer
    my $answer = $said.trim.lc;
    if $answer.starts-with('s') {
        show-the-whole-change($root, %gate, %item);
        return the-answer-about($root, %gate, %item, :$tries);
    }
    return True  if $answer.starts-with(any(<y a>));
    return False if $answer.starts-with(any(<n r v>));
    return Bool  if $tries + 1 >= 3;
    say phrase('approve.say-y-n-or-s');
    the-answer-about($root, %gate, %item, :tries($tries + 1));
}

sub show-the-whole-change(IO::Path $root, %gate, %item) is export {
    my $diff = whole-change($root, %gate<base>, %gate<candidate>, %item<files>.list);
    say '';
    print $diff ne '' ?? $diff !! no-difference-in(%item<files>.list);
    say '';
}

# ------------------------------------------------------------ the yes

#| Every item got a yes: record it against this exact tree, signed where
#| the person has a key, and offer to send it where the commit will go.
sub record-the-yes(IO::Path $root, %gate, %signer, Str :$by, Str :$out, Str :$note = '' --> Int) is export {
    my $who  = %signer<by> // $by // the-person-at-this-terminal($root);
    my %tree = repository => %gate<repository>, base => (%gate<base> eq 'none' ?? Str !! %gate<base>), candidate => %gate<candidate>;
    my %approval = approval-body(%tree, %gate<proposal_digest>, :by($who), :method(%signer ?? 'ssh-signature' !! 'terminal'), :$note);
    %approval<signature> = sign-approval(%approval, %signer<key>) if %signer;
    my $ref = store-approval($root, %approval);
    if $out.defined {
        $out.IO.spurt(json-encode(%approval) ~ "\n");
        say phrase('approve.written-to', out => $out);
    }
    say '';
    say pretty(%signer
        ?? phrase('approve.the-yes-is-recorded', who => $who, key => %signer<key>.subst($*HOME.Str, '~'), how-found => how-the-key-was-found(%signer<found>))
        !! phrase('approve.recorded-unsigned', who => $who));
    say phrase('approve.it-covers-this-change');
    say phrase('approve.kept-in-git', ref => $ref);
    $*IZ4-INTENT-CHANGED = True;      # a person agreed to a change of intent: enforcement is made sure of
    return say-how-to-sign() unless %signer;

    remember-signer($root, %signer<key>, $who) if %signer<found> eq 'as you said';
    send-approval($root, $ref);
    0;
}

sub the-person-at-this-terminal(IO::Path $root --> Str) {
    my ($rc, $email, $) = git($root.add(ROOT-NAME), 'config', 'user.email');
    $rc == 0 && $email.trim ne '' ?? $email.trim !! (%*ENV<USER> // phrase('approve.someone-at-this-terminal'));
}

sub say-how-to-sign(--> Int) {
    say '';
    .say for how-to-sign();
    0;
}

#| A line for a change that main has moved past, or nothing.  An approval
#| covers one exact tree, so agreeing before a rebase means agreeing again
#| after it.  It reads the refs already here and never fetches: a person
#| offline still gets to agree, and a stale ref only makes this say less.
sub behind-main(IO::Path $root, Str $candidate --> Str) {
    my $path = $root.add(ROOT-NAME);
    for <origin/HEAD origin/main main> -> $ref {
        my ($rc, $out, $) = git($path, 'rev-list', '--count', "{$candidate // 'HEAD'}..$ref");
        next unless $rc == 0;
        my $behind = $out.trim.Int;
        return Str unless $behind;
        return pretty(behind($behind, $ref));
    }
    Str;
}

#| A signed approval is no use to the gate on the far side until it is
#| there.  Offer to send it, so a person has no second command to find.
sub send-approval(IO::Path $root, Str $ref) {
    my $anchor = $root.add(ROOT-NAME);
    my ($rc, $listed, $) = git($anchor, 'remote');
    my @remotes = $rc == 0 ?? $listed.lines.grep(*.trim ne '') !! ();
    return unless @remotes;                       # nowhere to send it: the local gate has it already
    my $remote = @remotes.first('origin') // @remotes[0];
    say '';
    my $said = ask(phrase('approve.send-it-to', remote => $remote));
    if not $said.defined or $said.trim.lc.starts-with('n') {
        say phrase('approve.not-sent', remote => $remote, ref => $ref);
        return;
    }
    my ($pushed, $, $why-not) = git($anchor, 'push', $remote, $ref);
    say $pushed == 0
        ?? pretty(phrase('approve.sent-to', remote => $remote))
        !! phrase('approve.could-not-send', why => $why-not.trim.lines.tail // 'git push failed', remote => $remote, ref => $ref);
}
