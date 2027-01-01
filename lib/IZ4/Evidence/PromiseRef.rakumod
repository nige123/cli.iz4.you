# Copyright Nige Ltd. Author: Nigel Hamilton.
# A PromiseRef: the six strings that name one promise exactly, for signed
# evidence about it.  Who stands behind it (authority), which promise
# (invariant_id), which wording (revision), which file (document_sha256),
# which foundation beside it (foundation) and which rules read it
# (profile).  Evidence about one PromiseRef says nothing about another,
# even where the words are the same.
unit module IZ4::Evidence::PromiseRef;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Evidence::JSON;

#| The fields, in the order every statement writes them.
constant PROMISE-REF-FIELDS is export = <authority invariant_id revision document_sha256 foundation profile>;

#| The rules a PromiseRef is read by: an IZ4 in cards, found as the nearest
#| file, standing alone (an IZ4 inherits nothing from another file), its
#| promise's wording digested by iz4-invariant/5.
constant PROMISE-PROFILE is export = 'iz4-card/1';

#| The foundation every IZ4 carries, by the digest of its exact cards.
constant FOUNDATION-REF is export = 'iz4.you/foundation sha256:' ~ FOUNDATION-CARD-DIGEST;

#| A promise's revision: the digest of its exact words, named for the rule
#| that made it, so a later rule can never be mistaken for this one.
sub revision-of(IZ4::Intent::Document::Invariant $promise --> Str) is export {
    INVARIANT-DIGEST-RULE-CARD ~ ':' ~ invariant-digest-of($promise);
}

#| The PromiseRef of one of the project's own promises, as an Ordered.
#| The foundation's invariants are not a project's to declare: none has one.
sub promise-ref(IO::Path $iz4, IZ4::Intent::Document $doc, IZ4::Intent::Document::Invariant $promise --> Ordered) is export {
    ordered(
        'authority'       => $doc.namespace,
        'invariant_id'    => $promise.id,
        'revision'        => revision-of($promise),
        'document_sha256' => sha256-file($iz4),
        'foundation'      => FOUNDATION-REF,
        'profile'         => PROMISE-PROFILE,
    );
}

#| What is wrong with a PromiseRef read from elsewhere, or '' when its
#| shape is right.  Shape only: whether it names a real promise is a
#| separate question, answered against the file.
sub promise-ref-problem($ref --> Str) is export {
    return 'a PromiseRef must be an object' unless $ref ~~ Associative;
    my @unknown = $ref.keys.grep({ $_ ∉ PROMISE-REF-FIELDS });
    return "a PromiseRef has no field '{@unknown.sort.head}'" if @unknown;
    for PROMISE-REF-FIELDS.list -> $field {
        my $value = $ref{$field};
        return "a PromiseRef needs '$field' as a non-empty string" unless $value ~~ Str && $value.chars;
    }
    return "'document_sha256' must be 64 lower-case hex digits" unless $ref<document_sha256> ~~ / ^ <[0..9 a..f]> ** 64 $ /;
    '';
}
