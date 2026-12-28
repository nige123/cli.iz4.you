# Copyright Nige Ltd. Author: Nigel Hamilton.
# Handing some text to the person's own editor and taking back what they
# saved: $VISUAL, then $EDITOR, then vi, as other programs do.
unit module IZ4::CLI::Editor;

use IZ4::Words;

#| The text, edited by the person.  It goes in a file of its own under the
#| temporary directory, so nothing in the project changes while they edit;
#| the file is gone afterwards.  An editor that fails leaves the text as
#| it was, and says so.
sub edit-in-the-editor(Str $text --> Str) is export {
    my $file = $*TMPDIR.add("iz4-draft-{$*PID}-{now.Int}.iz4");
    $file.spurt($text);
    LEAVE { try $file.unlink }
    my @editor = (%*ENV<VISUAL> || %*ENV<EDITOR> || 'vi').words;
    my $run = try run |@editor, $file.Str;
    unless $run and $run.exitcode == 0 {
        note phrase('cli.the-editor-failed', editor => @editor.head);
        return $text;
    }
    $file.slurp;
}
