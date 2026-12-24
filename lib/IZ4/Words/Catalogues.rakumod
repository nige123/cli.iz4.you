# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::Catalogues;

#| Where each part's words are kept, by language.  A catalogue is a module
#| of its own, lib/IZ4/Words/<LANGUAGE>/<Part>.rakumod, and is read the
#| first time its part speaks and not before, so iz4 reads the words of the
#| one command it was asked and no others.
#|
#| A new part, or a part in a new language, is a new module and one line
#| here.  The module is named in full on its line: the compiled iz4
#| carries only the modules it can see named.

use IZ4::Settings;

#| The words of a part in a language; nothing where nobody has written them.
#| A part whose words a program reads is said in English only.
sub catalogue-for(Str $language, Str $part --> Hash) is export {
    return %() if $part eq any(WORDS-PROGRAMS-READ) and $language ne 'en';
    given $language {
        when 'en' { in-english($part) // %() }
        default   { %() }
    }
}

my sub in-english(Str $part) {
    given $part {
        when 'add'         { require IZ4::Words::EN::Add <&add-in-english>; add-in-english() }
        when 'agent'       { require IZ4::Words::EN::Agent <&agent-in-english>; agent-in-english() }
        when 'agents'      { require IZ4::Words::EN::Agents <&agents-in-english>; agents-in-english() }
        when 'approve'     { require IZ4::Words::EN::Approve <&approve-in-english>; approve-in-english() }
        when 'check'       { require IZ4::Words::EN::Check <&check-in-english>; check-in-english() }
        when 'cli'         { require IZ4::Words::EN::CLI <&cli-in-english>; cli-in-english() }
        when 'coach'       { require IZ4::Words::EN::Coach <&coach-in-english>; coach-in-english() }
        when 'core'        { require IZ4::Words::EN::Core <&core-in-english>; core-in-english() }
        when 'gate'        { require IZ4::Words::EN::Gate <&gate-in-english>; gate-in-english() }
        when 'gate-screen' { require IZ4::Words::EN::GateScreen <&gate-screen-in-english>; gate-screen-in-english() }
        when 'help'        { require IZ4::Words::EN::Help <&help-in-english>; help-in-english() }
        when 'init'        { require IZ4::Words::EN::Init <&init-in-english>; init-in-english() }
        when 'intent'      { require IZ4::Words::EN::Intent <&intent-in-english>; intent-in-english() }
        when 'legacy-hook' { require IZ4::Words::EN::LegacyHook <&legacy-hook-in-english>; legacy-hook-in-english() }
        when 'machine'     { require IZ4::Words::EN::Machine <&machine-in-english>; machine-in-english() }
        when 'promise'     { require IZ4::Words::EN::Promise <&promise-in-english>; promise-in-english() }
        when 'read'        { require IZ4::Words::EN::Read <&read-in-english>; read-in-english() }
        when 'register'    { require IZ4::Words::EN::Register <&register-in-english>; register-in-english() }
        when 'review'      { require IZ4::Words::EN::Review <&review-in-english>; review-in-english() }
        when 'seen'        { require IZ4::Words::EN::Seen <&seen-in-english>; seen-in-english() }
        when 'settle'      { require IZ4::Words::EN::Settle <&settle-in-english>; settle-in-english() }
        when 'status'      { require IZ4::Words::EN::Status <&status-in-english>; status-in-english() }
        when 'suggest'     { require IZ4::Words::EN::Suggest <&suggest-in-english>; suggest-in-english() }
        when 'test'        { require IZ4::Words::EN::Test <&test-in-english>; test-in-english() }
        when 'tui'         { require IZ4::Words::EN::TUI <&tui-in-english>; tui-in-english() }
        when 'tui-asking'  { require IZ4::Words::EN::TUIAsking <&tui-asking-in-english>; tui-asking-in-english() }
        when 'tui-change'  { require IZ4::Words::EN::TUIChange <&tui-change-in-english>; tui-change-in-english() }
        when 'upgrade'     { require IZ4::Words::EN::Upgrade <&upgrade-in-english>; upgrade-in-english() }
        default            { Nil }
    }
}
