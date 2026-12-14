# iz4 approve: a person's yes to a change of intent, one question at a
# time, each shown with what changed.
unit module IZ4::Command::Approve;

use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::Gate;
use IZ4::Help;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::CLI::Repository;
use IZ4::Command::Settle;

#| What a person is asked about, one thing at a time.  A change to the IZ4
#| is one question each.  A test that protects several promises and changed
#| once is one question, not one for each promise it names: the same change
#| asked three times teaches a person to say yes without reading.
sub approve-items(%r --> List) {
    my @items = |%r<changes>.map({ %( changes => ($_,), protections => (), files => (ROOT-NAME,), question => 'Is that right?' ) });
    my %group; my @order;
    for |%r<protections> -> %t {
        my $key = (%t<kind>, |(%t<files> // ())).join("\0");
        unless %group{$key}:exists { %group{$key} = []; @order.push: $key }
        %group{$key}.push: %t;
    }
    for @order -> $key {
        my @p = %group{$key}.list;
        @items.push: %( changes => (), protections => @p.List, files => (@p[0]<files> // ()).List,
                        question => @p[0]<kind> eq 'protection-rewritten'
                            ?? "Does it still protect {@p == 1 ?? 'it' !! 'them'}?" !! 'Is that right?' );
    }
    @items.List;
}

#| One item in words, and under a changed test the lines that changed in
#| it: a person agreeing to a change is shown the change.
sub approve-item-lines(IO::Path $root, %r, %item --> List) {
    my @p = |%item<protections>;
    my @l;
    if @p > 1 {
        my $detail = @p[0]<detail>.subst(@p[0]<id>, 'each of them');
        @l.push: "Protection of {+@p} promises: {@p[0]<kind>.subst('protection-', '')} - $detail";
        @l.push: "  $_" for @p.map(*.<id>);
    }
    else { @l.append: proposal-lines(%item) }
    if @p {
        for |%item<files> -> $f {
            my @changed = changed-lines($root, %r<base>, %r<candidate>, $f);
            next unless @changed;
            my @shown = @changed.head(8);
            @l.push: "What changed in $f:";
            @l.push: '  ' ~ (.chars > 110 ?? .substr(0, 107) ~ '...' !! $_) for @shown;
            @l.push: "  ... and {@changed - @shown} more changed line{@changed - @shown == 1 ?? '' !! 's'}; s shows them all" if @changed > @shown;
        }
    }
    @l.List;
}

sub approve-command(Str :$base, Str :$candidate, Str :$sign, Str :$by, Str :$out, Str :$note = '', Str :$file, Bool :$resolved = False --> Int) is export {
    {
        my $root = gate-root($file);
        user-error("--sign needs --by=YOU, the name the gate knows your key by. Once is enough: it is remembered.") if $sign.defined && !$by.defined;
        # the checks run here too: a person is only ever shown a proposal for a tree that is not blocked
        # the same command the gate runs a linked test with, so both see the same result
        my $cmd = %*ENV<IZ4_CHECK_CMD> // do {
            my ($rc, $o, $) = git($root.add(ROOT-NAME), 'config', '--get', 'iz4.checkCmd');
            $rc == 0 && $o.trim ne '' ?? $o.trim !! Str;
        };
        head('approve', $candidate.defined ?? "candidate $candidate" !! 'the staged change') unless $resolved;
        my %r = run-gate($root, :staged(!$candidate.defined), :$base, :$candidate, :check-cmd($cmd), :progress($resolved ?? Callable !! check-progress()));
        my %p = changes => %r<changes>, protections => %r<protections>;
        if %r<outcome> eq 'blocked' {
            # An invariant whose test fails is not a wall: it is a question for the
            # person, and they can answer it here.  Anything else blocked is shown.
            my @failed  = %r<checks>.grep({ .<outcome> eq 'failed' });
            my $only-tests = !%r<changes>.grep({ .<kind> eq any(<invalid foundation reused-name format-regressed>) });
            if @failed && $only-tests && person-here() && !$candidate.defined && !$resolved {
                return %EXIT-CODE<blocked> unless settle-failed($root, @failed);
                return approve-command(:$base, :$candidate, :$sign, :$by, :$out, :$note, :$file, :resolved);
            }
            say "  $_" for proposal-lines(%p);
            say "  ✗ {.<file>} ({.<invariants>.join(', ')}) failed" ~ (.<detail> ?? ": {.<detail>}" !! '') for @failed;
            say @failed && $only-tests
                ?? "Nothing to agree to yet: an invariant no longer holds. At a terminal, 'iz4 approve' asks which is right, the software or the invariant."
                !! 'Nothing to approve: a blocked finding is not a proposal. Fix it first.';
            return %EXIT-CODE<blocked>;
        }
        unless needs-agreement(%p) {
            say "Nothing needs agreement for candidate tree {%r<candidate>.substr(0, 12)}: no commitment or protection changed.";
            if %r<unstaged> {
                # the staged tree is what an approval binds to: an edit that is not in it was not looked at
                say pretty("? Not judged: {unstaged-words(%r<unstaged>.List)}.");
                say '';
                say pretty("next:  git add {%r<unstaged>.join(' ')}   then iz4 approve again");
            }
            return 0;
        }
        # one thing at a time: each change is its own small question, shown with what changed
        my @items = approve-items(%r);
        say "$_\n" with behind-main($root, $candidate);
        unless person-here() {
            say "This change alters what the software promises:";
            for @items -> %item { say "  $_" for approve-item-lines($root, %r, %item) }
            say '';
            say 'pending: agreement needs a person. At a terminal, they run:   iz4 approve';
            say 'Nothing was recorded.';
            return %EXIT-CODE<agreement-required>;
        }
        # who signs, found for them: said outright, last time's, or the key of theirs the gate here already trusts
        my %signer = $sign.defined ?? %( key => home-path($sign), by => $by, found => 'as you said' ) !! find-signer($root);
        user-error("there is no key at {%signer<key>}") if %signer && !%signer<key>.f;

        say @items == 1
            ?? 'This change alters what the software promises. Is it what you mean?'
            !! "This change alters what the software promises in {+@items} ways. One at a time:";
        for @items.kv -> $i, %item {
            say '';
            say "{$i + 1} of {+@items}" if @items > 1;
            say "  $_" for approve-item-lines($root, %r, %item);
            my $yes = Bool;
            my $tries = 0;
            loop {
                my $said = ask(%item<question> ~ ' [y yes / n no / s show the change] ');
                last without $said;                         # end of input: no answer
                my $a = $said.trim.lc;
                if $a.starts-with('s') {
                    # the whole change, as Git shows it, then the same question again
                    my $diff = whole-change($root, %r<base>, %r<candidate>, %item<files>.list);
                    say '';
                    print $diff ne '' ?? $diff !! "  (Git shows no difference in {%item<files>.join(', ')})\n";
                    say '';
                    next;
                }
                $yes = True  if $a.starts-with('y') || $a.starts-with('a');
                $yes = False if $a.starts-with('n') || $a.starts-with('r') || $a.starts-with('v');
                last if $yes.defined;
                last if ++$tries >= 3;
                say 'Type y if that is what you mean, n if it is not, s to see the whole change.';
            }
            unless $yes {
                say '';
                say $yes.defined
                    ?? 'Then nothing is agreed and nothing was recorded. Put the IZ4 or its tests the way you mean them, and commit again.'
                    !! 'No answer, so nothing was recorded.';
                return %EXIT-CODE<agreement-required>;
            }
        }
        my $who = %signer<by> // $by // do {
            my ($rc, $o, $) = git($root.add(ROOT-NAME), 'config', 'user.email');
            $rc == 0 && $o.trim ne '' ?? $o.trim !! (%*ENV<USER> // 'someone at this terminal');
        };
        my %snap = repository => %r<repository>, base => (%r<base> eq 'none' ?? Str !! %r<base>), candidate => %r<candidate>;
        my %a = approval-body(%snap, %r<proposal_digest>, :by($who), :method(%signer ?? 'ssh-signature' !! 'terminal'), :$note);
        %a<signature> = sign-approval(%a, %signer<key>) if %signer;
        my $ref = store-approval($root, %a);
        if $out.defined { $out.IO.spurt(json-encode(%a) ~ "\n"); say "approval written to $out" }
        say '';
        if %signer {
            my $how = %signer<found> eq 'as last time' ?? 'the key you used last time'
                   !! %signer<found> eq 'as you said'  ?? 'the key you named'
                   !!                                     "the key {%signer<found>}";
            say pretty("✓ Your yes is recorded, signed by $who with {%signer<key>.subst($*HOME.Str, '~')}, $how.");
        }
        else {
            say pretty("✓ Your yes is recorded by $who, unsigned.");
        }
        say "  It covers this exact change. If the change is edited, you will be asked again.";
        say "  Kept in Git as $ref.";
        $*IZ4-INTENT-CHANGED = True;      # a person agreed to a change of intent: enforcement is made sure of
        unless %signer {
            say '';
            say 'An unsigned yes counts on this machine only. To sign it, say once which key is yours:';
            say '  iz4 approve --sign=KEY --by=YOU      (remembered after that)';
            return 0;
        }
        remember-signer($root, %signer<key>, $who) if %signer<found> eq 'as you said';
        send-approval($root, $ref);
        0;
    }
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
        my $n = $out.trim.Int;
        return Str unless $n;
        return pretty("This change is $n commit{$n == 1 ?? '' !! 's'} behind $ref, and an approval covers this exact tree. Rebase first, or you will be asked again.");
    }
    Str;
}

#| A signed approval is no use to the gate on the far side until it is
#| there.  Offer to send it, so a person has no second command to find.
sub send-approval(IO::Path $root, Str $ref) {
    my $anchor = $root.add(ROOT-NAME);
    my ($rc, $remotes, $) = git($anchor, 'remote');
    my @remotes = $rc == 0 ?? $remotes.lines.grep(*.trim ne '') !! ();
    return unless @remotes;                       # nowhere to send it: the local gate has it already
    my $remote = @remotes.first('origin') // @remotes[0];
    say '';
    my $said = ask("Send your yes to $remote too, so the check there accepts it? [Y/n] ");
    if !$said.defined || $said.trim.lc.starts-with('n') {
        say "Not sent. When you want it there: git push $remote $ref";
        return;
    }
    my ($prc, $, $perr) = git($anchor, 'push', $remote, $ref);
    say $prc == 0
        ?? pretty("✓ Sent to $remote. Nothing more to do: the commit can go ahead.")
        !! "Could not send it ({$perr.trim.lines.tail // 'git push failed'}). When you can: git push $remote $ref";
}
