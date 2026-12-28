# Copyright Nige Ltd. Author: Nigel Hamilton.
# Drafting a test with an agent: for each invariant that has none, the
# agent's draft is shown and the person asked.  A draft is written only on
# a yes, and is marked for review on its first line.
unit module IZ4::Command::Test::Drafts;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Gate::Evidence;
use IZ4::Agents::Launcher;
use IZ4::Agents::Assist;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Test::Words;
use IZ4::Words;

#| What 'iz4 test' says comes in chunks, with a blank line between two.
class Chunks is export {
    has Bool $!begun = False;
    method next() {
        say '' if $!begun;
        $!begun = True;
    }
}

#| With an agent and a person present, the real test is drafted and the
#| person asked; a draft is written only on a yes, and is marked for review.
class Drafts is export {
    has IZ4::Intent::Document $.doc      is required;
    has IO::Path      $.root     is required;
    has Str           $.language is required;
    has Chunks        $.chunks   is required;
    has @.only;                # the invariants asked for; all of them when empty
    has @.written;             # (file, invariant) for each draft the person took
    has $.seconds = 0;         # how long the agent spent drafting

    method offer-each() {
        return self!say-there-is-no-agent unless agent-reachable();
        my $layout = gather-context($!root);
        my @todo   = self!those-without-a-test;
        for @todo.kv -> $k, $inv {
            my $place = @todo > 1 ?? ", {$k + 1} of {+@todo}" !! '';
            last if self!offer($inv, :$layout, :$place) eq 'quit';
        }
    }

    method !say-there-is-no-agent() {
        $!chunks.next;
        say phrase('test.no-agent-to-draft-with');
    }

    method !those-without-a-test(--> List) {
        my %evidence = evidence-for($!doc, $!root);
        my @only     = @!only;
        my $root     = $!root;
        my $language = $!language;
        $!doc.invariants.grep({
            .id.defined && (!@only || .id eq any(@only)) && %evidence<state>{.id} eq 'none'
                && !$root.add(scaffold($language, $_)[0]).e
        }).List;
    }

    #| One invariant: the agent's draft shown, and written if the person
    #| says yes.  Says what became of it: written, no, none or quit.
    method !offer($inv, :$layout, Str :$place --> Str) {
        my $file = scaffold($!language, $inv)[0];
        $!chunks.next;
        say "PROMISE {$inv.id}: {$inv.always}";

        my $began = now;
        my $draft = draft-from-the-agent($!doc, $inv, $!root, :language($!language), :$file, :$layout, :$place);
        $!seconds += now - $began;
        return 'none' without $draft;

        say '';
        say $draft.lines.map({ "    $_" }).join("\n");
        say '';
        my $answer = yes-no-or-quit("Write it to $file, marked for your review?");
        return $answer unless $answer eq 'yes';
        $!root.add($file).parent.mkdir;
        $!root.add($file).spurt(marked-draft($!language, $draft));
        @!written.push: ($file, $inv.id);
        'written';
    }
}

#| The agent's draft of one test, or nothing with the reason said.
sub draft-from-the-agent(IZ4::Intent::Document $doc, $inv, IO::Path $root, Str :$language!, Str :$file!, :$layout, Str :$place = '' --> Str) {
    my $reply = try while-waiting("your agent ({agent-short()}) is drafting $file$place",
        { agent-draft($doc, $inv, $root, :lang($language), :path($file), :$layout) });
    without $reply {
        say phrase('test.no-draft', why => $!.message.lines.head);
        return Str;
    }
    with $reply<cannot> {
        say phrase('test.the-agent-declined', why => $_);
        say phrase('test.a-scaffold-instead');
        return Str;
    }
    $reply<text>;
}
