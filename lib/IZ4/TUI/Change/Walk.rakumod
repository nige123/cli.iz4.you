# Copyright Nige Ltd. Author: Nigel Hamilton.
# Reading a change of intent in the full screen, one thing at a time, as
# iz4 approve asks it: the same items, said in the same words, with the
# lines that changed.  The walk only gathers the person's yes to each
# item.  It signs nothing: at the end the session hands the terminal to
# approve's own way of recording a yes, so there is one way to sign.
unit module IZ4::TUI::Change::Walk;

use IZ4;
use IZ4::Settings;
use IZ4::Gate;
use IZ4::CLI::Repository;
use IZ4::Command::Approve;
use IZ4::TUI::Change::Words;
use IZ4::Words;

#| One walk through one staged change.
class ChangeWalk is export {
    has Str      $.domain = '';
    has IO::Path $.root;
    has          %.gate;                  # the gate's reading of the staged change, with its checks
    has          @.items;                 # what is asked, one at a time, as approve asks it
    has          @.shown;                 # each item's lines, as approve shows them
    has          %.signer;                # who signs, as approve finds them; empty if nobody can yet
    has Int      $.at           is rw = 0;      # the item being read
    has Int      $.choice       is rw = 0;
    has Bool     $.confirming   is rw = False;
    has          $.confirm-from is rw = 0;      # when enter can first sign: keys before it are dropped
    has Str      $.flash        is rw = '';
    has          $.flash-at     is rw = 0;

    method count(--> Int)        { +@!items }
    method item()                { @!items[$!at] }
    method lines(--> List)       { (@!shown[$!at] // ()).List }
    method on-the-last(--> Bool) { $!at >= @!items.end }

    #| The person said yes to the item in front of them: on to the next, or
    #| to the confirm after the last.
    method yes-to-this(Num $now = now.Num) {
        $!choice = 0;
        return $!at++ unless self.on-the-last;
        $!confirming   = True;
        $!confirm-from = $now + TUI-CONFIRM-SETTLE;
    }

    #| Back one: from the confirm to the last item, or to the item before.
    #| False when there is nothing before, and the walk ends.
    method back(--> Bool) {
        $!choice = 0;
        return self!leave-the-confirm if $!confirming;
        return False unless $!at;
        $!at--;
        True;
    }

    method !leave-the-confirm(--> Bool) { $!confirming = False; True }

    #| Whether enter signs now: only once the confirm has been in front of
    #| the person for a moment.
    method may-sign(Num $now = now.Num --> Bool) { $!confirming && $now >= $!confirm-from }

    #| Each item in a line, for the confirm.
    method summaries(--> List) {
        @!shown.map({ (.head // '').trim }).List;
    }

    #| The key that signs, as a person would say where it is.
    method key-words(--> Str) {
        %!signer ?? %!signer<key>.Str.subst($*HOME.Str, '~') !! '';
    }

    #| The item's whole change, as Git has it, to read in full.
    method whole-diff(--> Str) {
        my $diff = whole-change($!root, %!gate<base>, %!gate<candidate>, self.item<files>.list);
        $diff ne '' ?? $diff !! phrase('tui-change.whole-diff.no-difference-in', self => self.item<files>.join(', '));
    }

    #| The file the item is about, to open in the person's editor.
    method file(--> IO::Path) { $!root.add(self.item<files>.head // ROOT-NAME) }

    method say(Str $line, $at = now.Num) { $!flash = $line; $!flash-at = $at }
}

#| Record the person's yes to what they read, as iz4 approve records it:
#| against the exact tree they read, signed with their key where they
#| have one.  It runs with the terminal handed over, so a key that asks
#| for its passphrase can, and the person reads what approve says.
sub sign-what-was-read(ChangeWalk $walk) is export {
    my $*IZ4-INTENT-CHANGED = False;
    record-the-yes($walk.root, $walk.gate, $walk.signer);
}

#| Read the staged change as approve reads it, its tests run with the same
#| command the gate runs them with.  A walk when there is something to say
#| yes to; otherwise the one line that says why there is not.
sub walk-the-change(IO::Path $iz4, Str :$domain = '' --> Any) is export {
    my $root  = $iz4.parent;
    my %gate  = run-gate($root, :staged, :check-cmd(check-command-for($iz4, %*ENV<IZ4_CHECK_CMD> // Str)),
                         :approvers(approvers-the-gate-uses()));
    return why-there-is-no-walk(%gate) // ChangeWalk.new(
        :$domain, :$root, :%gate,
        items  => approve-items(%gate),
        shown  => approve-items(%gate).map({ approve-item-lines($root, %gate, $_).List }).List,
        signer => find-signer($root),
    );
}

#| The allowed-signers file the gate is given on the command line, and so
#| in the commit hook: a yes is only called recorded when the hook that
#| reads it would agree.
sub approvers-the-gate-uses(--> IO::Path) is export {
    (%*ENV<IZ4_APPROVERS> // '').trim ne '' ?? %*ENV<IZ4_APPROVERS>.IO !! IO::Path;
}

#| The line that says why there is nothing to walk through, or nothing.
sub why-there-is-no-walk(%gate --> Str) {
    if %gate<outcome> eq 'blocked' {
        my $failed = failed-checks(%gate).head;
        return $failed && only-failing-tests-block(%gate) ?? phrase('tui-change.the-change-is-held', test => $failed<file>) !! phrase('tui-change.the-change-is-held-another-way');
    }
    return phrase('tui-change.nothing-to-agree') unless needs-agreement(what-is-proposed(%gate));
    return phrase('tui-change.already-signed') if (%gate<approval><status> // '') eq 'valid';
    Str;
}
