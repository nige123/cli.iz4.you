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

#| reliance/v1: a consumer says its build relies on a provider's promise,
#| through an exact implementation and binding.
sub reliance-statement(Str :$subject-name!, Str :$subject-sha256!, Str :$consumer!, Str :$revision!,
                       Ordered :$local-promise!, Ordered :$required-promise!, Str :$mapping!,
                       Str :$implementation-statement-sha256!, Str :$provider-sha256!, Str :$binding-sha256! --> Ordered) is export {
    statement(:$subject-name, :$subject-sha256, predicate => 'reliance/v1', with => ordered(
        'consumer'                        => $consumer,
        'revision'                        => $revision,
        'local_promise'                   => $local-promise,
        'required_promise'                => $required-promise,
        'mapping'                         => $mapping,
        'implementation_statement_sha256' => $implementation-statement-sha256,
        'provider_sha256'                 => $provider-sha256,
        'binding_sha256'                  => $binding-sha256,
    ));
}

#| verification/v1: a runner reports named checks on the exact subject of
#| a claim.  For reliance it also says what the protected build bound.
sub verification-statement(Str :$subject-name!, Str :$subject-sha256!, Str :$claim-sha256!, Str :$run-id!,
                           Str :$finished-at!, Str :$suite-sha256!, Str :$environment-sha256!, Str :$report-sha256!,
                           :@checks!, :@limitations = (), Str :$observed-binding-sha256, Str :$observed-provider-sha256 --> Ordered) is export {
    my @with =
        'claim_sha256'       => $claim-sha256,
        'run_id'             => $run-id,
        'finished_at'        => $finished-at,
        'suite_sha256'       => $suite-sha256,
        'environment_sha256' => $environment-sha256,
        'report_sha256'      => $report-sha256,
        'checks'             => @checks.map({ ordered('id' => .key, 'outcome' => .value) }).Array,
        'limitations'        => @limitations.Array;
    @with.push('observed_binding_sha256' => $_) with $observed-binding-sha256;
    @with.push('observed_provider_sha256' => $_) with $observed-provider-sha256;
    statement(:$subject-name, :$subject-sha256, predicate => 'verification/v1', with => ordered(|@with));
}
