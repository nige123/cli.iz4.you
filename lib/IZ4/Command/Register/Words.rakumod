# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 register`, `iz4 report` and `iz4 badge` say: which
# sentence is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Register.rakumod, each under a key that begins
# 'register.', so they can be read, rewritten and translated as writing.
unit module IZ4::Command::Register::Words;

use IZ4::Words;

use IZ4::Register;     # the register's address and the licence it offers

# ------------------------------------------------------------ connecting

sub how-to-connect($name --> Str) is export {
    phrase('register.how-to-connect', :$name, register-start => REGISTER-START);
}

#| Printed by every 'iz4 register': what registering includes, and that the
#| acceptance happens on the site.  Nothing here is a prompt, and no
#| command is gated on it.
sub trademark-licence-note(--> Str) is export {
    phrase('register.trademark-licence-note', licence => TRADEMARK-LICENCE, url => TRADEMARK-LICENCE-URL);
}

# ------------------------------------------------------------ a checkpoint

sub answered($code, $message --> Str)             is export { phrase('register.answered', code => $code, message => $message) }

sub registered($sequence, $rev, $predecessor --> Str) is export {
    phrase('register.registered.registered-declaration-checkpoint-revision', sequence => $sequence, rev => $rev)
        ~ ($predecessor.defined ?? phrase('register.registered.follows-checkpoint', predecessor => $predecessor) !! phrase('register.registered.the-first'));
}

#| What the register's refusal means, and the step that puts it right.
sub turned-down($error, :$name!, :$rev! --> Str) is export {
    given $error {
        when 'not_registered'  { phrase('register.turned-down.no-checkpoint-recorded-publish') }
        when 'no_evidence'     { phrase('register.turned-down.no-checkpoint-recorded-the', rev => $rev) }
        when 'no_declaration'  { phrase('register.turned-down.no-checkpoint-recorded-the-2', name => $name) }
        when 'digest_mismatch' { phrase('register.turned-down.no-checkpoint-recorded-the-3', rev => $rev) }
        when 'unauthorized'    { phrase('register.turned-down.no-checkpoint-recorded-the-4') }
        default                { phrase('register.nothing-recorded') }
    }
}

# ------------------------------------------------------------ the badge

sub the-badge-is-live() is export { (
    phrase('register.the-badge-is-live.the-badge-is-served'),
    phrase('register.the-badge-is-live.current-evidence-embedding-it'),
) }
