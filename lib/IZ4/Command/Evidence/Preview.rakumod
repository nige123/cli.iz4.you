# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 evidence preview: what sending a pack would send, and to whom each
# part would be shown, before anything is sent.  Nothing leaves here.
unit module IZ4::Command::Evidence::Preview;

use IZ4::Register;
use IZ4::Evidence::Statement;
use IZ4::Evidence::Pack;
use IZ4::Evidence::Preview;
use IZ4::CLI::Talk;
use IZ4::Words;

#| What the register would receive from this pack, with the things named
#| in --public shown to anyone and everything else to the workspace only.
sub evidence-preview-command(Str $dir, Str :$public = '', Bool :$json = False --> Int) is export {
    my @public = public-things($public);
    my %read   = read-pack($dir.IO);
    user-error(phrase('evidence.pack-refused', reasons => %read<refusal><reasons>.join(', '))) if %read<refusal>;
    my %preview = preview-of($dir.IO, %read<findings>, :@public);
    %preview<schema> = 'iz4-evidence-preview/1';
    %preview<sent>   = False;
    return print-preview-json(%preview) if $json;
    show-preview($dir, %preview, @public);
    0;
}

sub public-things(Str $public --> List) {
    my @things = $public.split(',', :skip-empty)».trim;
    my @wrong  = @things.grep(* ∉ THINGS);
    user-error(phrase('evidence.preview.not-a-thing', wrong => @wrong.join(', '), things => THINGS.join(', '))) if @wrong;
    @things.List;
}

sub print-preview-json(%preview --> Int) { say json-encode(%preview); 0 }

sub show-preview(Str $dir, %preview, @public) {
    my @rows = %preview<statements>.List;
    answer('evidence preview', $dir,
        [phrase('evidence.preview.nothing-sent', count => @rows.elems, destination => %preview<destination>)],
        statement-rows(@rows),
        [stays-here-words(%preview<stays_here>)],
        [phrase('evidence.preview.what-private-means')],
        [next-words($dir, @public)]);
}

sub statement-rows(@rows --> List) is export {
    return (phrase('evidence.preview.none'),) unless @rows;
    my $width = @rows.map(*<speaks_for>.chars).max;
    @rows.map({ sprintf("  %-18s %-{$width}s  %s", predicate-short(.<predicate_type>), .<speaks_for>, things-line(.<things>)) }).List;
}

sub things-line(%things --> Str) {
    THINGS.grep({ %things{$_}:exists }).map({ "$_ %things{$_}" }).join(', ');
}

sub stays-here-words(%stays --> Str) is export {
    phrase('evidence.preview.stays-here', statements => %stays<statements>.elems, objects => %stays<objects>);
}

sub next-words(Str $dir, @public --> Str) {
    return phrase('evidence.preview.next-public', :$dir) unless @public;
    phrase('evidence.preview.next-private', :$dir);
}
