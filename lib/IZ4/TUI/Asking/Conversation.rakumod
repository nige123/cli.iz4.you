# Copyright Nige Ltd. Author: Nigel Hamilton.
# A new promise, asked for in the full screen.  The coach that iz4 add
# runs on a plain terminal runs here too, unchanged, in the background:
# when it asks, its question comes to the screen and waits for the
# person's answer; when it tells, its line is shown.  So the questions,
# the challenges and the last "Add it?" are the same wherever a promise
# is made, and the owner still decides.
unit module IZ4::TUI::Asking::Conversation;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Intent::Coach;
use IZ4::Intent::Coach::Words;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;
use IZ4::CLI::Words;
use IZ4::TUI::Asking::Words;
use IZ4::Words;

#| What the screen sends the coach when the person leaves the promise out:
#| the coach stops where it is, and nothing is added.
class X::Left is Exception { method message(--> Str) { 'the person left this promise out' } }

#| One conversation about one new promise.
class Conversation is export {
    has IO::Path $.iz4      is required;
    has Str      $.domain   = '';
    has          @.told;                     # what was said, [who, line] each, oldest first
    has Str      $.question is rw = '';      # what is asked now; '' while the coach thinks
    has Str      $.stage    = 'when';        # when, always, protects, confirm or name
    has Str      $.typed    is rw = '';      # the answer being typed
    has Bool     $!yes-or-no = False;        # the question wants a yes or a no, not words for the card
    has Str      $.ended    = '';            # once it is over, the line the home screen says
    has Str      $.added    = '';            # the promise's name, if one was added
    has Channel  $!asked    = Channel.new;   # from the coach to the screen
    has Channel  $!answers  = Channel.new;   # from the screen to the coach
    has          $!coaching;                 # the coach at work, in the background
    has          %!coached;                  # what it settled on, before the name
    has          %!words-for;                # the person's last answer about each part of the card

    #| Start the coach, with what the IZ4 says it is for and who for.
    method begin() {
        my $doc     = cards-of($!iz4);
        my $asked   = $!asked;
        my $answers = $!answers;
        my &tell = -> $line { $asked.send(('tell', $line)) };
        my &ask  = -> $prompt {
            $asked.send(('ask', $prompt));
            my $answer = $answers.receive;              # waits here until the person answers
            X::Left.new.throw if $answer ~~ X::Left;
            $answer;
        };
        my ($for-what, $for-who) = ($doc.for-what, $doc.for-who);
        $!coaching = start { coached-or-left(&ask, &tell, $for-what, $for-who) };
        self;
    }

    method is-over(--> Bool) { $!ended ne '' }
    method words-for(Str $stage --> Str) { %!words-for{$stage} // '' }
    method waits-for-the-person(--> Bool) { $!question ne '' }

    #| Take what the coach said and asked since the last frame, and see
    #| whether it has finished.
    method take-what-was-said() {
        while $!asked.poll -> ($kind, $text) {
            $kind eq 'tell' ?? self!hear($text) !! self!asked($text);       # it tells, or it asks
        }
        self!see-if-the-coach-is-done;
    }

    #| Whether what was said is words for the card: something was said, to
    #| a question about the promise itself, not a yes or a no.
    method !is-words-for-the-card(Str $said --> Bool) {
        return False if $said eq '';
        return False if $!yes-or-no;
        ?($!stage eq any(<when always protects>));
    }

    #| The person's answer, typed and sent with enter.
    method answer() {
        return unless self.waits-for-the-person;
        my $said = $!typed;
        @!told.push: ['you', $said eq '' ?? '(enter)' !! $said];
        ($!typed, $!question) = ('', '');
        %!words-for{$!stage} = $said if self!is-words-for-the-card($said);
        return self!name-it($said) if $!stage eq 'name';
        $!answers.send($said);
    }

    #| The person leaves the promise out, whatever is being asked.
    method leave() {
        return self!over(phrase('tui-asking.nothing-added-here')) if $!stage eq 'name' or not $!coaching;
        $!answers.send(X::Left.new);
    }

    # ------------------------------------------------------------ what the coach says

    method !hear(Str $text) {
        @!told.push: ['coach', $_] for $text.lines.grep(*.trim ne '');
        $!stage = 'when'     if $text.contains(phrase('coach.which-situations-exactly'));
        $!stage = 'always'   if $text.starts-with('When ') and $text.contains('what must remain true');
        $!stage = 'protects' if $text.contains(phrase('coach.that-restates-always')) or $text.starts-with(phrase('coach.nothing-protected'));
    }

    #| A question.  Its words stay as the coach put them, but for the
    #| prompt mark at the end, which the screen draws itself.
    method !asked(Str $prompt) {
        my @lines = $prompt.lines.map(*.trim).grep({ $_ ne '' && $_ ne '>' });
        $!stage     = stage-of-the-question($prompt, $!stage);
        $!yes-or-no = so $prompt ~~ / '[' <[yY]> '/' <[nN]> ']' /;
        return self!take-the-question-from-what-was-told unless @lines;
        @!told.push: ['coach', $_] for @lines.head(*-1);
        $!question = @lines.tail;
    }

    #| A bare prompt: the coach said its question just before, as lines of
    #| its own.  Those lines become the question.
    method !take-the-question-from-what-was-told() {
        my @said;
        @said.unshift(@!told.pop[1]) while @!told and @!told.tail[0] eq 'coach';
        $!question = @said.join(' ') || phrase('tui-asking.thinking');
    }

    method !see-if-the-coach-is-done() {
        return unless $!coaching;
        return if $!coaching.status ~~ Planned;
        return if $!asked.poll.defined;
        my $promise = $!coaching;
        $!coaching = Nil;
        return self!over(phrase('tui-asking.the-asking-stopped', why => $promise.cause.message)) if $promise.status ~~ Broken;
        %!coached = $promise.result;
        given %!coached<outcome> {
            when 'add'         { self!ask-for-a-name }
            when 'not-iz4'     { self!over(phrase('tui-asking.not-for-the-iz4', where => %!coached<advice>)) }
            when 'needs-human' { self!over(phrase('tui-asking.left-for-you', why => phrase('coach.only-the-owner-can-say'))) }
            default            { self!over(phrase('tui-asking.nothing-added-here')) }
        }
    }

    # ------------------------------------------------------------ the name

    method !ask-for-a-name() {
        $!stage = 'name';
        @!told.push: ['coach', phrase('tui-asking.name-it-why')];
        $!question = phrase('tui-asking.name-it-question');
    }

    #| Add the promise under the name the person gave, or say why that name
    #| cannot be used and ask again.
    method !name-it(Str $said) {
        my $name = $said.trim;
        my $why  = name-problem($name, $!domain);
        return self!ask-again($name, $why) if $why;
        my $id = try add-the-promise($!iz4, $name, %!coached, :$!domain);
        return self!ask-again($name, $!.message) without $id;
        $!added = $id;
        self!over(phrase('tui-asking.promise-added', name => $id.split('.').head));
    }

    method !ask-again(Str $name, Str $why) {
        @!told.push: ['coach', $name eq '' ?? phrase('cli.a-name-like') !! phrase('cli.that-name-cannot-be-used', answer => $name, why => $why)];
        $!question = phrase('tui-asking.name-it-question');
    }

    method !over(Str $line) { $!ended = $line; $!question = '' }
}

#| The coach's conversation, or skipped when the person left it.
sub coached-or-left(&ask, &tell, $for-what, $for-who --> Hash) {
    CATCH { when X::Left { return %( outcome => 'skipped' ) } }
    coach-invariant(:&ask, :&tell, :$for-what, :$for-who);
}

#| Which part of the card a question is about.  The coach does not say,
#| so its question is read for it; a bare prompt stays where it was.
sub stage-of-the-question(Str $prompt, Str $was --> Str) {
    return 'when'     if $prompt.contains(phrase('coach.reach-question'));
    return 'protects' if $prompt.starts-with('PROTECTS:');
    return 'confirm'  if $prompt.starts-with('Add it as');
    return $was       if $prompt.trim eq '>' or $was eq 'protects';
    $was eq 'when' ?? 'always' !! $was;
}

#| Why a name cannot be used, or ''.
sub name-problem(Str $name, Str $domain --> Str) {
    return phrase('cli.a-name-like') if $name eq '';
    my $trial = is-identity($name) ?? $name !! $name ~ '.' ~ ($domain || 'example.com');
    identity-problem($trial);
}

#| Write the promise into the IZ4, exploring, as iz4 add does.
sub add-the-promise(IO::Path $iz4, Str $name, %coached, Str :$domain --> Str) {
    my ($id, $) = choose-identity($iz4, $name, :namespace($domain || Str), :text(%coached<text>));
    add-invariant($iz4, %coached<text>, :name($id), :because(%coached<because>), :reach(%coached<reach>));
}
