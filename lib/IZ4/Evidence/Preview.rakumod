# Copyright Nige Ltd. Author: Nigel Hamilton.
# What would leave this machine, before anything does.  A preview reads a
# local pack and says, statement by statement, what the register would
# receive, what each statement speaks for, which of its four things would
# be public and which private, and what stays here.  It sends nothing.
#
# The register holds a statement whole: private means only the
# workspace's members see it, never that part of it stays behind.  What
# does stay behind is what the register does not take: statements of a
# kind it does not hold, and the files the statements are about.
unit module IZ4::Evidence::Preview;

use IZ4::Evidence::Statement;
use IZ4::Evidence::Pack;
use IZ4::Evidence::Trust;

#| The things each kind of statement can disclose, one at a time.  The
#| register reads the same table (%THINGS_OF in IZ4::Model::Evidence).
constant THINGS-OF is export = %(
    'promise/v1'        => <promise>,
    'implementation/v1' => <claim identity>,
    'reliance/v1'       => <claim identity>,
    'verification/v1'   => <evidence>,
    'withdrawal/v1'     => <claim>,
);

constant THINGS is export = <promise claim evidence identity>;

#| What sending this pack would send, with @public the things a person
#| would make public.  Everything else is private.
sub preview-of(IO::Path $dir, @findings, :@public --> Hash) is export {
    my %by-statement = @findings.map({ .statement-sha256 => $_ });
    my @sent   = @findings.grep({ THINGS-OF{predicate-short(.predicate) // ''} });
    my @stays  = @findings.grep({ !THINGS-OF{predicate-short(.predicate) // ''} });
    %(
        destination => 'iz4.you',
        statements  => @sent.map({ row-of($dir, $_, %by-statement, @public) }).Array,
        stays_here  => %(
            statements => @stays.map(*.predicate).Array,
            objects    => files-in($dir.add('objects')),
        ),
    );
}

sub row-of(IO::Path $dir, Finding $finding, %by-statement, @public --> Hash) {
    my $kind = predicate-short($finding.predicate);
    %(
        bundle_sha256  => $finding.bundle-sha256,
        predicate_type => $finding.predicate,
        speaks_for     => spoken-for($finding, %by-statement) // '',
        bytes          => $dir.add('bundles').add($finding.bundle-sha256 ~ '.json').s,
        things         => THINGS-OF{$kind}.map({ $_ => ($_ ∈ @public ?? 'public' !! 'private') }).Hash,
    );
}

sub files-in(IO::Path $dir --> Int) { $dir.d ?? $dir.dir.grep(*.f).elems !! 0 }
