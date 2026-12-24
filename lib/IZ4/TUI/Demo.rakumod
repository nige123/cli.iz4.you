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
        baked('fresh-daily',      'bread is sold',      't/fresh.t',
              'Bread sold today was baked today.', "a customer's trust in what they buy"),
        baked('allergens-listed', 'a cake is shown',    't/allergens.t',
              'Every allergen in a cake is listed beside it.', "a customer's health"),
        baked('orders-kept',      'an order is placed', 't/orders.t',
              'An order placed is an order kept, or the customer is told why.', "a customer's plans"),
        baked('charged-once',     'a card is charged',  't/charge.t',
              'A customer is charged once for an order, never twice.', "a customer's money"),
    );
}

my sub baked($name, $when, $test, $always, $protects --> ShownPromise) {
    ShownPromise.new(:$name, :id($name ~ "." ~ DEMO-DOMAIN), :$when, :$test, :$always, :$protects, :mark<held>);
}

#| What happens in each scene: the story's new lines, how charged-once
#| stands, and the line of feedback.
my constant SCENES = (
    %( feed => ('10:02  an agent is changing the checkout',),
       mark => 'held', invite => phrase('tui.demo-invite') ),
    %( feed => ('10:04  it asks to commit 3 files', '10:04  iz4 runs the tests of the promises they touch'),
       mark => 'held', running => True ),
    %( feed => ('10:05  t/charge.t failed: a card was charged twice', '10:05  iz4 kept the commit back, and asked a person'),
       mark => 'broken', invite => '✕ charged-once is broken by the change. The commit waits for a person.' ),
    %( feed => ('10:09  the agent fixed the checkout, and asks again',),
       mark => 'broken', running => True ),
    %( feed => ('10:10  t/charge.t passed: the commit went in',),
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
    my @lines = "IS FOR WHAT?", "Fresh bread and cakes, ordered online and collected in the shop.", '',
                "IS FOR WHO?", "The bakery's customers, and the people who bake for them.", '';
    for bakery() -> $p {
        @lines.append: "PROMISE {$p.id}", '',
                       "  WHEN      {$p.when}",
                       "  ALWAYS    {$p.always}",
                       "  PROTECTS  {$p.protects}", '';
    }
    @lines.join("\n");
}
