# Copyright Nige Ltd. Author: Nigel Hamilton.
# A promise an agent drafted, whole: its name, WHEN, ALWAYS and PROTECTS,
# shown together and edited together in the person's editor, as a card.
unit module IZ4::Command::Suggest::Draft;

use IZ4::Settings;
use IZ4;
use IZ4::Words;

#| The fields of a card, in the order a card says them.
constant DRAFT-FIELDS is export = <NAME WHEN ALWAYS PROTECTS>;

class Draft is export {
    has Str $.name     = '';
    has Str $.when     = '';
    has Str $.always   = '';
    has Str $.protects = '';

    #| The draft from what the agent said about one candidate.
    method from-candidate(%candidate --> Draft) {
        self.new(
            name     => name-of(%candidate<name> // ''),
            when     => (%candidate<when>     // '').trim,
            always   => (%candidate<text>     // '').trim,
            protects => (%candidate<protects> // '').trim,
        );
    }

    #| The draft as a person edits it: the card's headings, one field each,
    #| under a few lines of help that are read and then ignored.
    method as-text(--> Str) {
        my @lines = phrase('suggest.draft-help').lines.map({ "# $_" });
        @lines.push: '';
        @lines.push: sprintf('%-9s %s', $_, self.field($_)) for DRAFT-FIELDS;
        @lines.join("\n") ~ "\n";
    }

    #| What the person saved, read back as a draft.  A line that starts
    #| with a heading begins that field; the lines under it carry on.
    method from-text(Str $text --> Draft) {
        my %field;
        my $current;
        for $text.lines -> $line {
            next if $line.starts-with('#');
            with heading-of($line) -> $heading {
                $current = $heading;
                %field{$current} = $line.substr($heading.chars).trim;
                next;
            }
            next without $current;
            %field{$current} = (%field{$current}, $line.trim).grep(* ne '').join(' ');
        }
        self.new(
            name     => name-of(%field<NAME> // ''),
            when     => %field<WHEN>     // '',
            always   => %field<ALWAYS>   // '',
            protects => %field<PROTECTS> // '',
        );
    }

    method field(Str $heading --> Str) {
        given $heading {
            when 'NAME'     { $!name     }
            when 'WHEN'     { $!when     }
            when 'ALWAYS'   { $!always   }
            when 'PROTECTS' { $!protects }
        }
    }

    #| The headings a card needs and this draft leaves empty.  A name may
    #| be left out: iz4 asks for one when the promise is added.
    method what-is-missing(--> List) {
        <WHEN ALWAYS PROTECTS>.grep({ self.field($_) eq '' }).List;
    }

    method is-whole(--> Bool) { not self.what-is-missing }
}

#| The heading a line of the card begins with, if any.
sub heading-of(Str $line --> Str) {
    DRAFT-FIELDS.first({ $line eq $_ or $line.starts-with("$_ ") or $line.starts-with("$_\t") }) // Str;
}

#| A name as a person or an agent wrote it, made into the words of one:
#| lower case, joined by hyphens.  The project's domain is added later.
sub name-of(Str $said --> Str) {
    my $name = $said.trim.lc;
    return $name if $name.contains('.');      # a whole name, domain and all
    $name.subst(/ <-[a..z0..9]>+ /, '-', :g).subst(/ ^ '-'+ | '-'+ $ /, '', :g);
}
