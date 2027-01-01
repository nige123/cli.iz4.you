# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 evidence send: the one step that lets signed statements leave this
# machine.  It shows what the preview shows, asks for a yes, then sends
# each statement the register holds to the register this project reports
# to.  There they are private to the workspace: making any part public is
# a person's decision, made on the register, never here.
unit module IZ4::Command::Evidence::Send;

use IZ4;
use IZ4::Register;
use IZ4::Evidence::Statement;
use IZ4::Evidence::Pack;
use IZ4::Evidence::Preview;
use IZ4::Command::Evidence::Preview;
use IZ4::Intent::Coach;
use IZ4::CLI::Talk;
use IZ4::CLI::Help;
use IZ4::Words;

#| Send the statements in a pack, after a person says yes (or --yes).
sub evidence-send-command(Str $dir, Bool :$yes = False, Str :$file, Bool :$json = False --> Int) is export {
    my ($url, $token) = where-to-send($file);
    my %read = read-pack($dir.IO);
    user-error(phrase('evidence.pack-refused', reasons => %read<refusal><reasons>.join(', '))) if %read<refusal>;
    my %preview = preview-of($dir.IO, %read<findings>);
    my @rows    = %preview<statements>.List;
    return say-there-is-nothing($dir, :$json) unless @rows;

    show-what-would-go($dir, %preview) unless $json;
    return say-nothing-was-sent($dir) unless $yes || the-person-agrees();

    my @sent = @rows.map({ send-one($dir.IO, $url, $token, $_) });
    return print-sent-json(%preview, @sent) if $json;
    say-what-happened($dir, %preview<destination>, @sent);
}

#| The register's address for statements, and this project's token for it.
sub where-to-send(Str $file --> List) {
    my $reports = register-url(resolve-target($file)) // user-error(phrase('evidence.send.not-connected'));
    my $token   = token-for($reports) // user-error(phrase('evidence.send.no-token', url => $reports));
    (evidence-statements-url($reports), $token);
}

sub the-person-agrees(--> Bool) {
    user-error(phrase('evidence.send.needs-yes')) unless interactive();
    yes-no(ask(phrase('evidence.send.send-them')), default => False);
}

#| One bundle, sent as its exact bytes: what the register said, and why.
sub send-one(IO::Path $dir, Str $url, Str $token, %row --> Hash) {
    my $bundle = $dir.add('bundles').add(%row<bundle_sha256> ~ '.json').slurp;
    my ($code, $reply) = submit-report($url, $token, $bundle);
    my $outcome = do given $code {
        when 201 { 'received' }
        when 200 { 'again' }
        default  { 'refused' }
    };
    %( |%row, :$outcome, code => $code, why => ($outcome eq 'refused' ?? why-refused($code, $reply) !! '') );
}

sub why-refused(Int $code, Str $reply --> Str) {
    return $reply if $code == 0;
    json-field($reply, 'message') // "the register answered $code";
}

sub show-what-would-go(Str $dir, %preview) {
    answer('evidence send', $dir,
        [phrase('evidence.send.will-send', count => %preview<statements>.elems, destination => %preview<destination>)],
        statement-rows(%preview<statements>.List),
        [stays-here-words(%preview<stays_here>)]);
}

sub say-what-happened(Str $dir, Str $destination, @sent --> Int) {
    my @refused = @sent.grep(*<outcome> eq 'refused');
    my $closing = @refused
        ?? phrase('evidence.send.some-refused', refused => @refused.elems, count => @sent.elems, :$destination)
        !! phrase('evidence.send.all-there', count => @sent.elems, :$destination);
    answer('evidence send', $dir,
        @sent.map({ outcome-line($_) }).List,
        [pretty($closing)],
        [phrase('evidence.send.next-public', :$destination)]);
    @refused ?? 1 !! 0;
}

sub outcome-line(%sent --> Str) {
    my $kind   = predicate-short(%sent<predicate_type>) // %sent<predicate_type>;
    my $speaks = %sent<speaks_for>;
    pretty do given %sent<outcome> {
        when 'received' { phrase('evidence.send.received', :$kind, :$speaks) }
        when 'again'    { phrase('evidence.send.again', :$kind, :$speaks) }
        default         { phrase('evidence.send.refused', :$kind, :$speaks, why => %sent<why>) }
    };
}

sub say-nothing-was-sent(Str $dir --> Int) {
    say phrase('evidence.send.not-sent');
    2;
}

sub say-there-is-nothing(Str $dir, Bool :$json --> Int) {
    return print-sent-json(%(destination => 'iz4.you'), ()) if $json;
    answer('evidence send', $dir, [phrase('evidence.send.nothing')]);
    0;
}

sub print-sent-json(%preview, @sent --> Int) {
    say json-encode(%(
        schema      => 'iz4-evidence-send/1',
        destination => %preview<destination>,
        statements  => @sent.map({ %( bundle_sha256 => .<bundle_sha256>, predicate_type => .<predicate_type>,
                                      outcome => .<outcome>, code => .<code>, why => .<why> ) }).Array,
    ));
    @sent.grep(*<outcome> eq 'refused') ?? 1 !! 0;
}
