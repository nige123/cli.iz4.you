# Copyright Nige Ltd. Author: Nigel Hamilton.
# The demo: iz4 at work on a made-up bakery, in five scenes.  An agent
# changes the checkout; iz4 runs the tests of the promises the change
# touches; one breaks, and the commit waits for a person; the test is made
# to pass; everything holds.  Nothing here touches the person's files,
# runs anything or signs anything: it is a story told with the home screen.
unit module IZ4::TUI::Demo;

use IZ4::TUI::Home;
use IZ4::TUI::Words;
use IZ4::Words;

constant DEMO-DOMAIN is export = 'bakery.example.com';

#| The bakery's promises, as their story begins: all held.
sub bakery(--> List) {
    (
        baked('fresh-daily',      phrase('tui.bakery.bread-is-sold'),      't/fresh.t',
              phrase('tui.bakery.bread-sold-today-was'), phrase('tui.bakery.a-customer-s-trust')),
        baked('allergens-listed', phrase('tui.bakery.a-cake-is-shown'),    't/allergens.t',
              phrase('tui.bakery.every-allergen-in-a'), phrase('tui.bakery.a-customer-s-health')),
        baked('orders-kept',      phrase('tui.bakery.an-order-is-placed'), 't/orders.t',
              phrase('tui.bakery.an-order-placed-is'), phrase('tui.bakery.a-customer-s-plans')),
        baked('charged-once',     phrase('tui.bakery.a-card-is-charged'),  't/charge.t',
              phrase('tui.bakery.a-customer-is-charged'), phrase('tui.bakery.a-customer-s-money')),
    );
}

my sub baked($name, $when, $test, $always, $protects --> ShownPromise) {
    ShownPromise.new(:$name, :id($name ~ "." ~ DEMO-DOMAIN), :$when, :$test, :$always, :$protects, :mark<held>);
}

#| What happens in each scene: the story's new lines, how charged-once
#| stands, and the line of feedback.
my constant SCENES = (
    %( feed => (phrase('tui.baked.an-agent-is-changing'),),
       mark => 'held', invite => phrase('tui.demo-invite') ),
    %( feed => (phrase('tui.baked.it-asks-to-commit'), phrase('tui.baked.iz-runs-the-tests')),
       mark => 'held', running => True ),
    %( feed => (phrase('tui.baked.t-charge-t-failed'), phrase('tui.baked.iz-kept-the-commit')),
       mark => 'broken', invite => phrase('tui.baked.charged-once-is-broken') ),
    %( feed => (phrase('tui.baked.the-agent-fixed-the'),),
       mark => 'broken', running => True ),
    %( feed => (phrase('tui.baked.t-charge-t-passed'),),
       mark => 'held', invite => phrase('tui.demo-done') ),
);

sub demo-scenes(--> Int) is export { SCENES.elems }

#| The home screen as it is in one scene of the story.
sub demo-scene(Int $k --> Home) is export {
    my $at       = ($k max 0) min SCENES.end;
    my %scene    = SCENES[$at];
    my @promises = bakery();
    @promises[3].mark = %scene<mark>;
    my $home = Home.new(:domain(DEMO-DOMAIN), :demo, :@promises, :lens(3));
    $home.feed    = SCENES[0..$at].map({ |.<feed> }).List;
    $home.invite  = %scene<invite> // '';
    $home.running = %scene<running> ?? @promises[3].test !! '';
    $home;
}

#| The bakery's IZ4, to read: what a person would see in the file.
sub demo-iz4-text(--> Str) is export {
    my @lines = "IS FOR WHAT?", phrase('tui.demo-iz4-text.fresh-bread-and-cakes'), '',
                "IS FOR WHO?", phrase('tui.demo-iz4-text.the-bakery-s-customers'), '';
    for bakery() -> $p {
        @lines.append: "PROMISE {$p.id}", '',
                       "  WHEN      {$p.when}",
                       "  ALWAYS    {$p.always}",
                       "  PROTECTS  {$p.protects}", '';
    }
    @lines.join("\n");
}
