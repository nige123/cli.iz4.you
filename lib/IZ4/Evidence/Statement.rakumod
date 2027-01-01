# Copyright Nige Ltd. Author: Nigel Hamilton.
# in-toto Statement v1 for IZ4 evidence: one subject, one predicate, the
# exact bytes a signature will cover.  The predicates are the neutral
# ones the IZ4 exchange contract names (promise, implementation, reliance,
# verification, withdrawal); each says what one party asserts, and none
# says that anything passed unless a check ran and reported it.
unit module IZ4::Evidence::Statement;

use IZ4::Evidence::JSON;
use IZ4::Evidence::PromiseRef;

constant STATEMENT-TYPE   is export = 'https://in-toto.io/Statement/v1';
constant PREDICATE-PREFIX is export = 'https://iz4.you/attestations/';

#| The neutral predicates, by their short names.  A predicate type is the
#| prefix and the short name, exactly.
constant PREDICATE-NAMES is export = <promise/v1 implementation/v1 reliance/v1 verification/v1 withdrawal/v1>;

sub predicate-type(Str $short --> Str) is export { PREDICATE-PREFIX ~ $short }

#| The short name of a predicate type, or Nil when it is not one of ours.
sub predicate-short(Str $type --> Str) is export {
    return Nil unless $type.starts-with(PREDICATE-PREFIX);
    my $short = $type.substr(PREDICATE-PREFIX.chars);
    $short ∈ PREDICATE-NAMES ?? $short !! Nil;
}

#| A statement about one subject, as an Ordered in the contract's order.
sub statement(Str :$subject-name!, Str :$subject-sha256!, Str :$predicate!, Ordered :$with! --> Ordered) is export {
    ordered(
        '_type'         => STATEMENT-TYPE,
        'subject'       => [ ordered('name' => $subject-name, 'digest' => ordered('sha256' => $subject-sha256)) ],
        'predicateType' => predicate-type($predicate),
        'predicate'     => $with,
    );
}

#| promise/v1: the owner declares this named promise in this exact file.
#| The subject is the file's bytes.  It declares; it approves nothing.
sub promise-statement(Ordered $ref, Str :$subject-name = 'IZ4', Str :$supersedes --> Ordered) is export {
    my @with = 'promise' => $ref;
    @with.push('supersedes_statement_sha256' => $_) with $supersedes;
    statement(:$subject-name, subject-sha256 => $ref.Hash<document_sha256>, predicate => 'promise/v1', with => ordered(|@with));
}

#| implementation/v1: an implementer maps its artefact to a promise.
sub implementation-statement(Ordered $ref, Str :$subject-name!, Str :$subject-sha256!, Str :$software!,
                             Str :$revision!, Str :$target!, Str :$release-sha256, Ordered :$source --> Ordered) is export {
    my @with = 'promise' => $ref, 'software' => $software, 'revision' => $revision, 'target' => $target;
    @with.push('release_sha256' => $_) with $release-sha256;
    @with.push('source' => $_) with $source;
    statement(:$subject-name, :$subject-sha256, predicate => 'implementation/v1', with => ordered(|@with));
}

#| withdrawal/v1: whoever made a statement takes it back.  The subject is
#| the original statement's bytes.
sub withdrawal-statement(Str :$statement-sha256!, Str :$reason-code!, Str :$effective-at!, Str :$replacement --> Ordered) is export {
    my @with = 'reason_code' => $reason-code, 'effective_at' => $effective-at;
    @with.push('replacement_statement_sha256' => $_) with $replacement;
    statement(subject-name => 'statement', subject-sha256 => $statement-sha256, predicate => 'withdrawal/v1', with => ordered(|@with));
}
