# Copyright Nige Ltd. Author: Nigel Hamilton.
# Every number iz4 paces or limits itself by, and every mark and colour it
# draws, named and explained in one place.  Change a value here and all
# that uses it follows.
#
# What is not here: what other programs read from iz4 (schema names, exit
# codes, the version of the section it keeps in an agent's file).  Those
# are contracts, and each stays beside the code that keeps it.
unit module IZ4::Settings;

# ------------------------------------------------------------ time

#| Seconds one linked test may run before it is stopped and reported as a
#| timeout.  --timeout changes it for one command.
constant CHECK-TIMEOUT is export = 300;

#| How many linked tests run at once.  Status runs several, so a person is
#| not kept waiting; the gate runs one at a time, so a commit is never held
#| by two tests that collide.  IZ4_JOBS or 'git config iz4.jobs' overrides both.
constant STATUS-JOBS is export = 8;
constant GATE-JOBS   is export = 1;

#| Seconds the register is given to answer before iz4 gives up.
constant REGISTER-TIMEOUT is export = 15;

#| Seconds between two frames of the spinner.
constant SPINNER-PAUSE is export = 0.1;

# ------------------------------------------------------------ how far iz4 looks

#| Directories climbed, at most, looking for the IZ4 that governs a place.
#| No real path is this deep: it only makes sure the walk ends.
constant SEARCH-UP-LEVELS is export = 128;

#| Commits walked back, at most, to find what was already agreed since a
#| turn began.
constant SETTLE-LIMIT is export = 200;

#| Ignored files linked into the tree the tests run in, at most.
constant ENVIRONMENT-PATHS-READ is export = 2000;

# ------------------------------------------------------------ a draft's length

#| How long a drafted line may be, in words.  An IZ4 is read before every
#| change; a line longer than this is skimmed, and a skimmed invariant is
#| a lost one.  The budget is for drafts only: a person's own words are
#| theirs to keep at any length.
constant DRAFT-WORDS         is export = 25;
constant DRAFT-PROTECTS-WORDS is export = 20;
constant DRAFT-WHEN-WORDS   is export = 15;

#| Candidates kept from an agent's reply: a handful a person can weigh.
constant SUGGESTIONS-KEPT       is export = 5;
constant REVIEW-CANDIDATES-KEPT is export = 2;

#| Words from the start of an invariant that stand for it when a test is
#| matched to it by its opening.
constant OPENING-WORDS is export = 6;

# ------------------------------------------------------------ what an agent is shown

#| Of a README or a changelog: its first lines.
constant CONTEXT-HEAD-LINES is export = 80;

#| Of the repository's layout: how deep, and how many files.
constant CONTEXT-DEPTH is export = 3;
constant CONTEXT-FILES is export = 60;

#| An existing test shown as an example of the house style: the smallest
#| one with something in it, and its first lines.
constant EXAMPLE-TEST-BYTES is export = 200;
constant EXAMPLE-TEST-LINES is export = 60;

# ------------------------------------------------------------ widths

#| Text written into an IZ4 is wrapped at this width.
constant WRAP-WIDTH is export = 80;

#| On a card, the column where a field's words begin, and how far a list
#| item's words are indented.
constant CARD-WORDS-COLUMN is export = 12;
constant CARD-ITEM-INDENT  is export = 6;

#| The words of a comment line in a scaffolded test, before its mark.
constant TEST-COMMENT-WIDTH is export = 76;

#| A terminal that does not say how wide it is, and the narrowest width
#| worth believing.
constant SCREEN-WIDTH     is export = 80;
constant NARROWEST-SCREEN is export = 20;

#| How wide prose runs on a screen: a short answer, a paragraph under a
#| title, the longer part of a help screen.
constant ANSWER-WIDTH    is export = 72;
constant PARAGRAPH-WIDTH is export = 74;
constant HELP-WIDTH      is export = 76;

#| Cells in the progress bar.
constant PROGRESS-BAR-WIDTH is export = 20;

# ------------------------------------------------------------ how much is shown

#| A digest or a revision, shortened as Git shortens one.
constant SHORT-ID is export = 12;

#| The longest a quoted piece of text runs before it ends in three dots:
#| a phrase, a changed line, an invariant's first sentence.
constant SHORT-TEXT     is export = 60;
constant CHANGED-LINE   is export = 110;
constant FIRST-SENTENCE is export = 140;

#| Of what something else said: the register's reply, a failed test's
#| output, a line that skips a test, a line that names a missing dependency.
constant REGISTER-REPLY  is export = 300;
constant CHECK-DETAIL    is export = 400;
constant SKIP-LINE       is export = 80;
constant DEPENDENCY-LINE is export = 160;

#| Lines shown before "and N more": changed lines at an approval, a failed
#| test's own words, the commits an upgrade brings, files left unstaged.
constant CHANGED-LINES-SHOWN  is export = 8;
constant TEST-LINES-SHOWN     is export = 4;
constant UPDATE-COMMITS-SHOWN is export = 8;
constant UNSTAGED-PATHS-SHOWN is export = 3;

#| A mistyped command: how many near ones are offered, and how many
#| letters apart still counts as near.
constant NEAR-COMMANDS-SHOWN is export = 3;
constant TYPO-DISTANCE       is export = 2;

# ------------------------------------------------------------ marks

#| The brand's mark, which opens a title, and its plain twin.
constant BRAND-MARK       is export = '◈';
constant BRAND-MARK-PLAIN is export = '*';

#| Before an invariant's name, what is known of it.  Each is a different
#| shape, so it reads without colour, and each has a plain twin for a
#| terminal that cannot draw it.
constant STATE-MARKS is export = %(
    held     => ('◆', '*'),
    promised => ('◇', 'o'),
    broken   => ('✕', 'x'),
    unknown  => ('?', '?'),
);

#| Before a line of a checklist: done, failed, not known, left as it was.
constant DONE-MARK      is export = '✓';
constant FAILED-MARK    is export = '✗';
constant UNSURE-MARK    is export = '?';
constant UNCHANGED-MARK is export = '·';

#| Before the one line that relays a verdict on finished work.
constant VERDICT-MARKS is export = %(
    pass        => '◈',
    warn        => '!',
    block       => '◇',
    needs_human => '?',
);

# ------------------------------------------------------------ colours

#| The brand's green as a terminal with full colour shows it, and the
#| nearest of the 256 where it cannot.  Ink stays the terminal's own.
constant INK-GREEN     is export = "\e[38;2;31;145;86m";
constant INK-GREEN-NEAREST is export = "\e[38;5;29m";

#| The terminal's own green, red and amber, for a tick, a cross and a doubt.
constant INK-TICK  is export = "\e[32m";
constant INK-RED   is export = "\e[31m";
constant INK-AMBER is export = "\e[33m";

constant INK-BOLD is export = "\e[1m";
constant INK-DIM  is export = "\e[2m";
constant INK-OFF  is export = "\e[0m";

# ------------------------------------------------------------ the full screen (iz4 tui)

#| The full screen's colours, as six hex digits: what each says, never
#| decoration.  Green is iz4's: the mark, the lens, the choices, what held.
#| Amber waits on a person; red failed.  Hairline draws the rules.  A
#| terminal of 256 colours is given the nearest; one of sixteen, its own.
constant TUI-SHADES is export = %(
    green    => ('1f9156', '29',  '32'),
    bright   => ('3ccf86', '42',  '32'),
    pale     => ('9fdcbc', '151', '92'),     # the heart, light, before the mark is whole
    amber    => ('e0a040', '179', '33'),
    red      => ('',       '',    '31'),
    hairline => ('2a3a33', '237', '2'),
);

#| The smallest window the full screen is drawn in.  Smaller, it says so
#| and waits for the window to grow.
constant TUI-MIN-ROWS is export = 24;
constant TUI-MIN-COLS is export = 80;

#| Seconds between frames while something moves (the welcome, a test
#| running), and how long a line of feedback stays before it fades.
constant TUI-FRAME      is export = 0.05;
constant TUI-FLASH-SECS is export = 8;

#| Seconds the confirm is on the screen before enter can sign.  A key
#| pressed before the person could see what they are signing never signs.
constant TUI-CONFIRM-SETTLE is export = 0.6;

#| How many of the coach's lines a new promise's screen shows at once.
constant TUI-TOLD-ROWS is export = 6;

#| The welcome, in milliseconds from its start.  Slow enough to read.
#| The mark is there, grey, from the start; then each part of it is lit
#| green as its invariant is named under it: the person at the top, 0,
#| humans first; then the right, the bottom and the left; then the heart,
#| 4, binding.  With all five lit the whole mark beats once, the brand is
#| said and held, and home takes over.
constant WELCOME-SHOWN is export = 300;     # the mark comes, grey
constant WELCOME-NAMED is export = 1300;    # 0, humans first, is lit and named
constant WELCOME-BEAT  is export = 1000;    # between one invariant and the next
constant WELCOME-GREEN is export = 6300;    # all five lit: the mark is green, and beats once
constant WELCOME-BRAND is export = 7300;    # iz4, the strapline, the person's promises
constant WELCOME-LAND  is export = 10300;   # after a pause to read the brand, the mark goes to its corner
constant WELCOME-END   is export = 10800;
constant WELCOME-STILL is export = 4000;    # with motion turned down: the brand alone, this long

#| The sizes the welcome's mark is drawn at, in columns, largest first;
#| a row is two columns' worth.  Each draws the brand's shapes cleanly.
#| The welcome takes the largest that fits the window with MARK-AIR rows
#| of space above and below it (and twice that either side); on a window
#| too small for that, the largest that fits at all.  At 80 by 24 that is
#| 44 while the foundation is named, and 36 under the brand's words.
constant MARK-SIZES is export = (84, 56, 44, 36);
constant MARK-AIR   is export = 3;

#| In the demo, seconds a scene is shown before the story moves on by
#| itself (0 moves it on at once; paused, it waits).
constant DEMO-SCENE-SECS is export = 6;

# ------------------------------------------------------------ the words

#| The parts whose words a program reads: the gate's iz4-gate/1 document,
#| and what a driver is answered.  A CI job or an agent matches those
#| sentences byte for byte, so they are said in English whatever language
#| the person at the terminal speaks.
constant WORDS-PROGRAMS-READ is export = <gate machine>;

# ------------------------------------------------------------ evidence packs

#| An evidence pack is untrusted until it is checked, so it is measured
#| before anything in it is read: a pack past these limits is refused whole.
#| Big enough for a project's statements and bundles; far too small to
#| hold a repository.
constant PACK-MOST-BYTES is export = 16 * 1024 * 1024;

#| The most bundles, and the most objects, one manifest may list.
constant PACK-MOST-ENTRIES is export = 1000;

#| The largest single JSON document read from a pack: a bundle or the
#| manifest.  A Sigstore bundle with its certificate chain is a few KB.
constant JSON-MOST-BYTES is export = 1024 * 1024;

#| How deep JSON may nest before the reader stops.  Statements nest five
#| levels; anything far deeper is built to exhaust a reader.
constant JSON-MOST-DEPTH is export = 32;

#| The Cosign versions whose signing and checking the tests have seen.  A
#| Cosign not listed is not used: it may write other bytes, or check less.
constant COSIGN-TESTED is export = <v3.1.7>;
