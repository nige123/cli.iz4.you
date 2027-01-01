# Copyright Nige Ltd. Author: Nigel Hamilton.
# Putting a signed bundle into an evidence pack on this machine: the
# bundle under its digest, the bytes it is about under theirs, and the
# manifest written again, sorted and each digest once.  A pack is a
# folder of plain files a person can read, copy or delete.
unit module IZ4::Evidence::Packing;

use IZ4;
use IZ4::Evidence::JSON;
use IZ4::Evidence::Pack;

#| Add one bundle, and the objects beside it, to the pack at $dir, making
#| the pack if it is not there.  Adding what is already there changes
#| nothing.  Returns the bundle's digest.
sub add-to-pack(IO::Path $dir, Str :$bundle!, Blob :$statement!, :@objects --> Str) is export {
    make-pack($dir);
    my $bytes  = $bundle.encode('utf8');
    my $digest = sha256-of($bytes);
    $dir.add('bundles').add("$digest.json").spurt($bytes);
    my @digests = @objects.map({ keep-object($dir, $_) });
    write-manifest($dir, %( bundle_sha256 => $digest, statement_sha256 => sha256-of($statement) ), @digests);
    $digest;
}

sub make-pack(IO::Path $dir) {
    mkdir $dir unless $dir.d;
    mkdir $dir.add($_) for <bundles objects>.grep({ !$dir.add($_).d });
}

sub keep-object(IO::Path $dir, Blob $bytes --> Str) {
    my $digest = sha256-of($bytes);
    $dir.add('objects').add($digest).spurt($bytes);
    $digest;
}

#| The manifest, with what was there and what is new, in digest order.
sub write-manifest(IO::Path $dir, %entry, @new-objects) {
    my $file = $dir.add('manifest.json');
    my %was  = $file.f ?? strict-json($file.slurp(:bin)) !! %( bundles => [], objects => [] );
    my %bundles = |%was<bundles>.map({ .<bundle_sha256> => $_ }), %entry<bundle_sha256> => %entry;
    my @objects = (|%was<objects>, |@new-objects).unique.sort;
    my @entries = %bundles.keys.sort.map({ ordered('bundle_sha256' => $_, 'statement_sha256' => %bundles{$_}<statement_sha256>) });
    $file.spurt(exact-bytes(ordered('schema' => EXCHANGE-SCHEMA, 'bundles' => @entries.Array, 'objects' => @objects.Array)));
}
