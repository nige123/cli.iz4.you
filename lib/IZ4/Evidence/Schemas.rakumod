# Copyright Nige Ltd. Author: Nigel Hamilton.
# The neutral predicates and the PromiseRef as JSON Schema, made from the
# same tables the checks read, so what is published and what is enforced
# cannot drift apart.  schemas/attestations/ holds these exact bytes, and
# a test keeps them equal.
unit module IZ4::Evidence::Schemas;

use IZ4::Evidence::JSON;
use IZ4::Evidence::PromiseRef;
use IZ4::Evidence::Predicates;
use IZ4::Evidence::Statement;

constant SCHEMA-DIALECT is export = 'https://json-schema.org/draft/2020-12/schema';
constant SCHEMA-BASE    is export = 'https://iz4.you/schemas/attestations/';

#| Every published schema: its file name and its document.
sub published-schemas(--> List) is export {
    ('promise-ref.schema.json' => promise-ref-schema(),
     |PREDICATE-NAMES.map({ .subst('/', '-') ~ '.schema.json' => predicate-schema($_) })).List;
}

sub promise-ref-schema(--> Ordered) is export {
    ordered(
        '$schema'              => SCHEMA-DIALECT,
        '$id'                  => SCHEMA-BASE ~ 'promise-ref.schema.json',
        'title'                => 'PromiseRef',
        'description'          => 'The six strings that name one promise exactly.',
        'type'                 => 'object',
        'required'             => PROMISE-REF-FIELDS.Array,
        'additionalProperties' => False,
        'properties'           => ordered(|PROMISE-REF-FIELDS.map({ $_ => kind-schema($_ eq 'document_sha256' ?? 'sha256' !! 'text') })),
    );
}

sub predicate-schema(Str $short --> Ordered) is export {
    my %fields = PREDICATE-FIELDS{$short};
    my @names  = (|%fields<required>.keys.sort, |%fields<optional>.keys.sort);
    ordered(
        '$schema'              => SCHEMA-DIALECT,
        '$id'                  => SCHEMA-BASE ~ $short.subst('/', '-') ~ '.schema.json',
        'title'                => predicate-type($short),
        'description'          => 'The predicate of an in-toto Statement v1 of this type.',
        'type'                 => 'object',
        'required'             => %fields<required>.keys.sort.Array,
        'additionalProperties' => False,
        'properties'           => ordered(|@names.map({ $_ => kind-schema(%fields<required>{$_} // %fields<optional>{$_}) })),
    );
}

#| The schema of one kind of value the tables name.
sub kind-schema(Str $kind --> Ordered) {
    given $kind {
        when 'ref'     { ordered('$ref' => 'promise-ref.schema.json') }
        when 'text'    { ordered('type' => 'string', 'minLength' => 1) }
        when 'sha256'  { ordered('type' => 'string', 'pattern' => '^[0-9a-f]{64}$') }
        when 'time'    { ordered('type' => 'string', 'format' => 'date-time', 'pattern' => 'Z$') }
        when 'mapping' { ordered('enum' => MAPPINGS.Array) }
        when 'texts'   { ordered('type' => 'array', 'items' => ordered('type' => 'string')) }
        when 'checks'  { checks-schema() }
        when 'source'  { source-schema() }
    }
}

sub checks-schema(--> Ordered) {
    ordered('type' => 'array', 'items' => ordered(
        'type' => 'object', 'required' => ['id', 'outcome'], 'additionalProperties' => False,
        'properties' => ordered('id' => kind-schema('text'), 'outcome' => ordered('enum' => CHECK-OUTCOMES.Array)),
    ));
}

sub source-schema(--> Ordered) {
    ordered('type' => 'object', 'required' => SOURCE-REQUIRED.Array, 'additionalProperties' => False,
        'properties' => ordered(
            'repository'  => kind-schema('text'),
            'commit'      => kind-schema('text'),
            'path'        => kind-schema('text'),
            'file_sha256' => kind-schema('sha256'),
            'symbol'      => kind-schema('text'),
            'start_line'  => ordered('type' => 'integer', 'minimum' => 1),
            'end_line'    => ordered('type' => 'integer', 'minimum' => 1),
        ));
}
