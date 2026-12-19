unit module IZ4::Intent::Coach;

#| Coaching for invariants.  Most developers have spent their careers
#| writing requirements, tests, tickets and implementation notes, and
#| will naturally type those into IZ4.  This module helps them find the
#| enduring truth underneath, or notice there is none.
#|
#| It behaves like a thoughtful senior developer asking one useful
#| question at a time, never a questionnaire.  Everything here is
#| deterministic and offline: a few plain heuristics, never a model.
#| A heuristic can only raise a question; the project owner decides what
#| must remain true, and nothing is added without their confirmation.

use IZ4::Intent::Document;

#| The rewrite test, asked of an ALWAYS that could be a task, a step or a
#| mechanism: a process can name a plausible protected interest, so
#| PROTECTS alone does not catch it.
constant REWRITE-TEST is export =
    'Would this still need to be true if the implementation and the process were completely replaced? If not, it is a task or a mechanism, not an invariant.';

#| The golden test, the question at the heart of every coaching exchange.
constant GOLDEN-TEST is export =
    'If the whole system were rewritten tomorrow, would we regret not '
    ~ 'telling the people and agents rebuilding it this?';

#| The first question of a card, WHEN ('reach' in the code): the situation
#| a promise applies in.
constant REACH-QUESTION is export = 'When does this apply? The situation, not the people.';

#| The third question of a card, PROTECTS: the human interest, as whose what.
constant PROTECTS-QUESTION is export = 'What must not be defeated? Say whose what: a person or people, and the thing of theirs at stake.';

#| Said when nothing a person would lose comes to mind: the surest sign
#| of a constraint rather than an invariant.
constant NOTHING-PROTECTED is export = 'If nothing a person would lose comes to mind, this is probably a constraint for the README, not an invariant.';

#| A reach too wide to say anything, or no answer at all (a 'y' typed at
#| a question that wanted words): asked about once, never refused.
sub vague-reach(Str $reach --> Bool) is export {
    my $r = $reach.lc.trim.subst(/<[.!]>+ $/, '');
    return True if $r.chars <= 2 || $r ~~ /^ [ 'yes' | 'ok' | 'okay' | 'no' | 'sure' | 'fine' ] $/;
    so $r ~~ /^ [ 'the ' | 'this ' ]? [ 'system' | 'software' | 'app' | 'application' | 'product' | 'everything' | 'all' | 'it' | 'code' ] $/;
}

# ------------------------------------------------------------ heuristics

#| Mechanisms that usually protect something worth stating: ask what
#| must stay true if the mechanism changes, rather than just saying no.
my @MECHANISMS = <
    argon2id argon2 bcrypt scrypt pbkdf2 webauthn passkey totp 2fa mfa
    tls https encryption encrypted e2ee csrf ssr backup
>;
my @MECHANISM-PHRASES = 'server-side rendering', 'rate limiting', 'audit log',
    'two-factor', 'end-to-end encryption', 'soft delete';

#| Technology and implementation words: today's choices, not intent.
my @TECHNOLOGY = <
    postgres postgresql mysql mariadb sqlite mongo mongodb redis memcached
    elasticsearch opensearch kafka rabbitmq sqs react vue svelte angular
    nextjs next.js nuxt nodejs node.js deno rails django flask fastapi laravel
    mojolicious raku perl python ruby php java javascript typescript golang
    kotlin elixir docker kubernetes k8s terraform ansible aws gcp azure s3
    heroku vercel netlify cloudflare nginx graphql grpc json yaml xml orm
    microservice microservices monolith cron sidekiq celery tailwind css
    html htmx jquery webpack vite stripe twilio sendgrid jwt uuid sql nosql
>;
my @IMPLEMENTATION-PHRASES =
    /:i^ \s* we \s+ use <|w>/, /:i <|w> built \s+ (with|on|in) <|w>/,
    /:i <|w> written \s+ in <|w>/, /:i <|w> implemented \s+ (with|in|using|as) <|w>/,
    /:i <|w> (database \s+ table|db \s+ table|column|endpoint|library|framework|schema \s+ migration|cache\w*) <|w>/;

my @REQUIREMENT-PATTERNS =
    /:i <|w> \d+ \s* (results?|items?|rows?|per \s+ page|ms|milliseconds?|seconds?|secs?|minutes?|mins?|hours?|px|pixels?|characters?|chars?|retries|attempts|mb|gb|kb|\%|percent) <|w>/,
    /:i <|w> per \s+ page <|w>/,
    /:i <|w> (button|colou?r|font|dropdown|modal|tooltip|page \s+ size|timeout|pagination|sort \s+ order) <|w>/,
    /:i <|w> (displays?|shows?) \s+ (a|an|the|\d+) <|w>/;

my @TASK-PATTERNS =
    /:i ^ \s* (add|implement|build|create|refactor|fix|migrate|upgrade|write|remove|rename|update|set \s+ up|todo|to \s+ do) <|w>/,
    /:i <|w> (todo|next \s+ sprint|story \s+ points?|acceptance \s+ criteria|ticket|backlog) <|w>/,
    /:i <|w> by \s+ (monday|tuesday|wednesday|thursday|friday|next \s+ week|the \s+ end \s+ of) <|w>/,
    /:i ^ \s* given <|w> .* <|w> when <|w> .* <|w> then <|w>/,
    /:i <|w> we \s+ (will|plan \s+ to|need \s+ to|should \s+ (add|build|implement)) <|w>/;

sub find-word(Str $text, @words, Bool :$plural = False --> Str) {
    for @words -> $w {
        # a whole word, never part of a longer one
        my $m = $plural
            ?? $text.match(/:i <!after <[a..z A..Z 0..9]>> $w s? <!before <[a..z A..Z 0..9]>> /)
            !! $text.match(/:i <!after <[a..z A..Z 0..9]>> $w <!before <[a..z A..Z 0..9]>> /);
        return ~$m if $m;
    }
    Str;
}

#| True when the text states independence from a technology ("works
#| without client-side JavaScript", "never depends on AWS"): that is a
#| statement of intent about the technology, not a choice of it.
sub independent-of(Str $text, Str $word --> Bool) {
    my $at = $text.lc.index($word.lc) // return False;
    my $before = $text.substr(0, $at).lc;
    so $before ~~ /[without|no|independent \s+ of|regardless \s+ of|free \s+ of|never \s+ (need|needs|require|requires|depend|depends) [\s+ on]?|not \s+ (need|require|depend) [\s+ on]?] \s+ [<[a..z \-]>+ \s+]? $/;
}

#| What a candidate invariant most likely is.  Returns a hash with 'kind'
#| (implementation, mechanism, requirement, task, vague or candidate) and
#| 'signal', the words that raised the question.  Only a hint: the coach
#| turns it into one question, never a verdict.
sub assess-candidate(Str $text --> Hash) is export {
    my $t = $text.trim;

    for @TASK-PATTERNS -> $re {
        return %( kind => 'task', signal => ~$/ ) if $t ~~ $re;
    }
    with find-word($t, @MECHANISMS, :plural) -> $m {
        return %( kind => 'mechanism', signal => $m ) unless independent-of($t, $m);
    }
    for @MECHANISM-PHRASES -> $p {
        return %( kind => 'mechanism', signal => $p ) if $t.lc.contains($p) && !independent-of($t, $p);
    }
    with find-word($t, @TECHNOLOGY) -> $w {
        return %( kind => 'candidate', signal => Str ) if independent-of($t, $w);
        return %( kind => 'implementation', signal => $w );
    }
    for @IMPLEMENTATION-PHRASES -> $re {
        return %( kind => 'implementation', signal => ~$/.trim ) if $t ~~ $re;
    }
    for @REQUIREMENT-PATTERNS -> $re {
        return %( kind => 'requirement', signal => ~$/.trim ) if $t ~~ $re;
    }
    return %( kind => 'vague', signal => $t ) if $t.words < 3;
    %( kind => 'candidate', signal => Str );
}

my constant STOPWORDS = set <
    a an the and or but of to for in on at by with from as is are was were be
    been being it its they them their this that these those there must should
    has have had do does did not no never always can cannot will would shall
    may might so because since why then than we our us you your i he she his
    her him who whom which what when where how all any each every only just
    very really also still stay stays remain remains true
>;

sub content-words(Str $s --> Set) {
    $s.lc.comb(/<[a..z0..9]>+/).grep({ $_ ∉ STOPWORDS && .chars > 1 })
      .map({ .subst(/ 's' $/, '') }).Set;
}

#| Whether a PROTECTS explains anything.  'circular' when it only restates the invariant ("Private
#| profiles are private" because "they must be private"); 'empty' when
#| there is nothing; otherwise 'ok'.
sub assess-because(Str $invariant, Str $because --> Str) is export {
    my $b = ($because // '').trim;
    return 'empty' if $b eq '';
    my $bw = content-words($b);
    return 'circular' if $bw.elems == 0;
    return 'circular' if $bw ⊆ content-words($invariant);
    'ok';
}

# ------------------------------------------------------- reason splitting

#| Words that mark a sentence as saying why, not what: consequences and
#| stakes, the shapes a reason takes when it is folded into the invariant
#| instead of standing under PROTECTS.  Words that rules use as often as
#| reasons ("cannot", "nobody", "never", "fails") are left out on purpose,
#| so a rule is not mistaken for its reason.
my regex reason-cue {
    :i <|w> [ <!after [merely | just | simply | only | not] \s+> because | 'so that' | 'is what makes' | 'must be able to' | would
            | harm | 'at a loss' | matters | rely | relies | 'the point'
            | 'the whole point' | 'the reason' | 'the worst' | 'at stake' ] <|w>
}

#| A connective that joins a rule to its reason inside one sentence:
#| "X, because Y", "X so that Y", "X, so Y", "X, which is why Y".
my regex connective {
    [ \s* ',' \s* 'so' \s+ | \s* ',' \s* 'which is why' \s+
    | ','? \s+ <!after [merely | just | simply | only | not] \s+> [ because | 'so that' ] \s+ ]
}

#| A sentence with any bracketed aside removed: an aside can hold an
#| example or an incident ("... (it was dropped twice because ...)") that
#| is not the invariant's reason.
sub without-asides(Str $s --> Str) { $s.subst(/ \s* '(' <-[()]>* ')' /, '', :g) }

#| Split $text into sentences, keeping each sentence's own end mark.
sub sentences(Str $text --> List) is export {
    $text.trim.split(/ <?after <[.!?]> > \s+ <?before <[A..Z "']> > /).grep(*.chars).List
}

#| The reason folded into a candidate, if there is one.  Returns
#| (claim, reason); reason is Str (undefined) when nothing was found.
#| Two shapes are recognised, looking only at the last sentence: a
#| connective inside it ("X, because Y" / "X, so Y") splits it there; a
#| closing sentence that reads as the stakes ("A confidently wrong price
#| sells work at a loss.") moves whole.  Only a hint: what it finds is
#| shown to the owner, never assumed.
sub split-reason(Str $text --> List) is export {
    my $whole     = $text.trim;
    my @sentences = sentences($whole);
    my $last      = @sentences[*-1];
    my @before    = @sentences[0 .. *-2];
    my $bare      = without-asides($last);
    with split-at-a-connective($bare, @before) { return $_ }
    return (@before.join(' '), $last) if @before && $bare ~~ &reason-cue && $last.words >= 4;
    ($whole, Str);
}

#| "X, because Y" or "X, so Y" in one sentence: (the claim, the reason).
#| Nothing when the sentence has no such shape, or when either side is too
#| short to be a claim or a reason.
sub split-at-a-connective(Str $sentence, @before) {
    my $m      = $sentence.match(/ ^ (.+?) <connective> (.+) $ /) // return Nil;
    my $claim  = (~$m[0]).trim.subst(/ <[,;:]> $ /, '').trim;
    my $reason = ~$m[1];
    # "X, so Y; Z": Y is the reason, Z is another rule that stays
    my $another-rule = '';
    if $reason ~~ / ^ (.+?) ';' \s+ (.+) $ / {
        ($reason, $another-rule) = ~$0, capitalised(~$1);
    }
    return Nil unless $claim.words >= 3 && $reason.words >= 3;
    ((|@before, with-a-full-stop($claim), |($another-rule ?? $another-rule !! Empty)).join(' '), with-a-full-stop(capitalised($reason)));
}

sub capitalised(Str $s --> Str)      { $s.substr(0, 1).uc ~ $s.substr(1) }
sub with-a-full-stop(Str $s --> Str) { $s ~~ / <[.!?]> $ / ?? $s !! $s ~ '.' }

# ------------------------------------------------------------- coaching

#| An IS FOR answer, reshaped to sit inside a question: its first
#| sentence, without the full stop, and only when it is short enough to
#| read as a phrase; otherwise empty, so the caller uses plain words.
sub in-sentence(Str $s --> Str) {
    my $t = sentences($s // '').head // '';
    $t = $t.trim.subst(/ <[.!]>+ $/, '');
    $t.words <= 14 ?? $t !! '';
}

#| Parse a yes/no answer: True, False, or Bool (undefined) for 'not sure'.
sub yes-no(Str $answer, Bool :$default --> Bool) is export {
    my $a = ($answer // '').trim.lc;
    return $default if $a eq '' && $default.defined;
    return True  if $a ~~ /^ (y|yes|yep|yeah|sure|definitely) <|w>/;
    return False if $a ~~ /^ (n|no|nope|not \s+ really) <|w>/;
    Bool;
}

# How a conversation ends, and how a step says it has not ended.
sub carry-on()                    { Nil }
sub skipped(--> Hash)             { %( outcome => 'skipped' ) }
sub needs-human(--> Hash)         { %( outcome => 'needs-human' ) }
sub not-for-iz4(Str $advice --> Hash) { %( outcome => 'not-iz4', advice => $advice ) }

#| One conversation about one candidate.  Each step either ends it, with
#| an outcome, or carries on, and the next step follows.
class Coaching {
    has     $.ask-with  is required;       # takes a prompt, returns the person's answer
    has     $.tell-with is required;       # shows a line
    has Str $.candidate is rw;             # what must remain true, as it stands
    has Str $.reach     is rw;             # WHEN
    has Str $.suggested-because is rw;     # a PROTECTS to offer
    has Str $.name;
    has Str $.who       is required;       # the people it is for, as a phrase
    has Str  $!because;                    # PROTECTS, once given
    has Bool $!settled = False;            # the candidate reads as enduring intent, or the person keeps it as written

    method answer(Str $prompt --> Str) { (($!ask-with)($prompt) // '').trim }
    method tell(Str $line)             { ($!tell-with)($line) }

    #| A card asks for its WHEN first when nothing has been said yet, then
    #| for what must remain true.
    method begin() {
        return carry-on() if $!candidate.defined;
        unless $!reach.defined {
            $!reach = self.ask-when-it-applies;
            return skipped() if $!reach eq '';
        }
        self.tell("When {$!reach}: what must remain true, whatever is rebuilt?");
        $!candidate = self.answer('> ');
        return skipped() if $!candidate eq '';
        carry-on();
    }

    method ask-when-it-applies(--> Str) {
        my $reach = self.answer(REACH-QUESTION ~ "\n> ");
        return $reach if $reach eq '' || !vague-reach($reach);
        self.tell("That covers a lot, and an invariant is only as clear as where it applies. Which situations exactly: which data, actions or moments?");
        my $more = self.answer('> ');
        $more ne '' ?? $more !! $reach;
    }

    #| A reason folded into the candidate is a good sign: it is taken out
    #| and offered as the PROTECTS.
    method take-out-a-folded-reason() {
        my ($claim, $reason) = split-reason($!candidate);
        return carry-on() without $reason;
        self.tell("It sounds like the reason is in there too. Keeping the invariant as: $claim");
        $!candidate = $claim;
        $!suggested-because //= $reason;
        carry-on();
    }

    #| One useful challenge at a time, and at most three refinements.
    method challenge-until-it-settles() {
        for ^4 {
            my %found = assess-candidate($!candidate);
            my $ended = self.challenge(%found<kind>, %found<signal>);
            return $ended if $ended.defined;
            return carry-on() if $!settled;
        }
        self.leave-it-to-the-owner('This still reads like detail rather than enduring intent. Nothing added: settle it with the project owner.');
    }

    method challenge(Str $kind, $signal) {
        given $kind {
            when 'candidate'      { self.keep-it-as-written }
            when 'vague'          { self.ask-for-more }
            when 'mechanism'      { self.challenge-a-mechanism($signal) }
            when 'implementation' { self.challenge-an-implementation($signal) }
            when 'requirement'    { self.challenge-a-requirement }
            when 'task'           { self.challenge-a-task }
            default               { carry-on() }
        }
    }

    method keep-it-as-written() {
        $!settled = True;
        carry-on();
    }

    method take(Str $refined) {
        $!candidate = $refined;
        carry-on();
    }

    method leave-it-to-the-owner(Str $why --> Hash) {
        self.tell($why);
        needs-human();
    }

    method ask-for-more() {
        my $more = self.answer("Say a little more: what exactly must remain true, and for whom?\n> ");
        return skipped() if $more eq '';
        self.take($more);
    }

    method challenge-a-mechanism($signal) {
        self.tell("It sounds like $signal is how it is done today.");
        my $refined = self.answer("What must remain true if $signal is replaced? "
            ~ "(enter if nothing: then it stays out of IZ4)\n> ");
        return self.take($refined) if $refined ne '';
        self.tell("Then leave it out of IZ4: record $signal in an ADR or the developer docs.");
        not-for-iz4('ADR or developer documentation');
    }

    method challenge-an-implementation($signal) {
        self.tell("That sounds like an implementation choice rather than an invariant.");
        my $replaceable = yes-no(self.answer(
            "If $signal were replaced tomorrow, could it still serve "
            ~ "the same people and purpose? [y/n] "));
        return self.leave-it-to-the-owner('That depends on intent only the project owner can settle. Nothing added.') without $replaceable;
        $replaceable ?? self.ask-what-outlives-it() !! self.ask-what-must-survive();
    }

    method ask-what-outlives-it() {
        self.tell("Then this probably doesn't belong in IZ4. Consider recording it in an ADR or developer documentation instead.");
        my $refined = self.answer("Does it protect something that must stay true whatever replaces it? "
            ~ "Say what, or press enter to leave it out.\n> ");
        return not-for-iz4('ADR or developer documentation') if $refined eq '';
        self.take($refined);
    }

    method ask-what-must-survive() {
        my $refined = self.answer("Then something about it must survive. What must remain true, "
            ~ "whatever the technology? (enter to keep it as written)\n> ");
        $refined eq '' ?? self.keep-it-as-written() !! self.take($refined);
    }

    method challenge-a-requirement() {
        my $who = $!who;
        self.tell("That reads like a requirement or setting for today's product, not enduring intent.");
        my $matters = yes-no(self.answer("Would $who be let down if it changed? [y/n] "));
        return self.leave-it-to-the-owner('That depends on intent only the project owner can settle. Nothing added.') without $matters;
        unless $matters {
            self.tell("Then it probably doesn't belong in IZ4: pin it with a test, or keep it in config or the README.");
            return not-for-iz4('tests, config or the README');
        }
        my $refined = self.answer("What exactly would let them down? Say it as what must remain true "
            ~ "(enter to keep it as written).\n> ");
        $refined eq '' ?? self.keep-it-as-written() !! self.take($refined);
    }

    method challenge-a-task() {
        self.tell("That reads like work to do. IZ4 records what must stay true, not tasks: track it in your issues or plan.");
        self.tell(REWRITE-TEST);
        my $refined = self.answer("Is there a lasting truth behind it? Say it, or press enter to leave it out.\n> ");
        return not-for-iz4('issues or a plan') if $refined eq '';
        self.take($refined);
    }

    method put-the-golden-test() {
        my $regret = yes-no(self.answer(GOLDEN-TEST ~ ' [y/n] '));
        return self.leave-it-to-the-owner("That depends on product intent only the project owner can settle. "
            ~ "Nothing added: ask them, then run 'iz4 add' again.") without $regret;
        return carry-on() if $regret;
        self.tell("Then it probably doesn't belong in IZ4.");
        not-for-iz4('the README, tests or developer documentation');
    }

    method ask-when-if-it-is-unsaid() {
        return carry-on() if $!reach.defined;
        $!reach = self.ask-when-it-applies;
        return skipped() if $!reach eq '';
        carry-on();
    }

    #| The suggestion is shown exactly as it would be written.
    method ask-what-it-protects() {
        my $hint = ($!suggested-because // '').trim;
        $!because = self.answer("PROTECTS: {PROTECTS-QUESTION}"
            ~ ($hint ne '' ?? "\n(enter to use the suggestion: $hint)" !! '') ~ "\n> ");
        $!because = $hint if $!because eq '' && $hint ne '';
        return self.question-a-circular-reason($hint) if assess-because($!candidate, $!because) eq 'circular';
        return carry-on() if $!because ne '';
        self.tell(NOTHING-PROTECTED ~ ' Say whose what, or press enter to leave it out.');
        $!because = self.answer('> ');
        return not-for-iz4('the README') if $!because eq '';
        carry-on();
    }

    #| A PROTECTS that restates ALWAYS is questioned once, never refused:
    #| the person's words stand unless they choose others.
    method question-a-circular-reason(Str $hint) {
        my $given = $!because;
        my $offer = $hint ne $given && assess-because($!candidate, $hint) eq 'ok' ?? $hint !! '';
        self.tell("That restates ALWAYS. What must not be defeated: which person, and what of theirs?");
        my $again = self.answer(($offer ne '' ?? "(enter to use the suggestion: $offer)" !! '(enter to keep it as written)') ~ "\n> ");
        $!because = $again ne '' ?? $again !! $offer ne '' ?? $offer !! $given;
        carry-on();
    }

    method confirm(--> Hash) {
        my $label = $!name.defined ?? "PROMISE {$!name}" !! 'a promise';
        self.tell("WHEN      {$!reach}");
        self.tell("ALWAYS    {$!candidate}");
        self.tell("PROTECTS  {$!because}");
        my $confirmed = yes-no(self.answer("Add it as $label? [Y/n] "), :default);
        return skipped() unless $confirmed;
        %( outcome => 'add', text => $!candidate, because => $!because, reach => $!reach );
    }
}

#| Coach one candidate towards an invariant, or away from IZ4.
#|
#| &ask takes a prompt and returns the person's answer (undefined at end
#| of input); &tell shows a line.  Returns a hash with 'outcome' - add,
#| not-iz4, needs-human or skipped - plus 'text' and 'because' (the
#| PROTECTS) when adding, and 'advice' saying where non-IZ4 content
#| belongs.
#|
#| The shape is: candidate, one useful challenge, refinement if needed,
#| the golden test, PROTECTS, confirm.  At most three refinements; the
#| person can leave at any question by pressing enter.
sub coach-invariant(
    :&ask!, :&tell!,
    Str :$candidate,
    Str :$for-what, Str :$for-who,
    Str :$name,
    Str :$suggested-because,
    Str :$reach,
    --> Hash
) is export {
    my $coaching = Coaching.new(
        ask-with          => &ask,
        tell-with         => &tell,
        candidate         => $candidate,
        reach             => $reach,
        suggested-because => $suggested-because,
        name              => $name,
        who               => (in-sentence($for-who) || 'the people this is for'),
    );
    $coaching.begin
        // $coaching.take-out-a-folded-reason
        // $coaching.challenge-until-it-settles
        // $coaching.put-the-golden-test
        // $coaching.ask-when-if-it-is-unsaid
        // $coaching.ask-what-it-protects
        // $coaching.confirm;
}
