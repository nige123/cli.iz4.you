# Copyright Nige Ltd. Author: Nigel Hamilton.
# The full screen's colours, said as this terminal can show them.  A style
# is a few names joined by '+': green for iz4's own (the mark, the lens,
# the choices, what held), pale for the heart of the mark before it is
# whole, bright for the moment something is done, amber
# for what waits on a person, red for what failed, rule for the hairlines,
# bold, dim and rev.  The words always carry the meaning without colour.
unit module IZ4::TUI::Palette;

use IZ4::Settings;

#| How many colours this terminal shows: 24 bits, 8 (256 colours) or 4
#| (the sixteen named).
sub colour-depth(--> Int) is export {
    return 24 if (%*ENV<COLORTERM> // '') eq 'truecolor' | '24bit';
    return 8  if (%*ENV<TERM> // '').contains('256color');
    4;
}

#| A colour as six hex digits, for the terminal's own cursor.
sub shade-hex(Str $name --> Str) is export { (TUI-SHADES{$name} // ('',))[0] }

#| The SGR parameters for one colour at this terminal's depth.
sub colour-sgr(Str $name --> Str) is export {
    my @shade = |(TUI-SHADES{$name} // return '');
    my $depth = colour-depth();
    return '38;2;' ~ @shade[0].comb(2).map({ :16($_) }).join(';') if $depth == 24 and @shade[0];
    return "38;5;@shade[1]" if $depth >= 8 and @shade[1];
    @shade[2];
}

#| The escape that sets a style.  Without colour, green and bright become
#| bold, so what iz4 marks still stands out, and rule becomes dim.
sub sgr(Str $style, Bool $colour --> Str) is export {
    return "\e[0m" if $style eq '';
    my @codes = '0', |$style.split('+').map({ code-for($_, $colour) });
    "\e[" ~ @codes.grep(*.chars).join(';') ~ 'm';
}

#| The SGR code for one part of a style.
sub code-for(Str $part, Bool $colour --> Str) {
    given $part {
        when 'bold'             { '1' }
        when 'dim'              { '2' }
        when 'rev'              { '7' }
        when 'rule'             { $colour ?? colour-sgr('hairline') !! '2' }
        when 'green' | 'bright' { $colour ?? colour-sgr($part) !! '1' }
        when 'pale'             { $colour ?? colour-sgr($part) !! '2' }
        when 'amber' | 'red'    { $colour ?? colour-sgr($part) !! '' }
        default                 { '' }
    }
}
