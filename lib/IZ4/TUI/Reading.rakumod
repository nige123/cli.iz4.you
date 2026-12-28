# Copyright Nige Ltd. Author: Nigel Hamilton.
# The home screen, read from a real project: its IZ4, the tests that name
# each promise, and the last run of them.  Nothing is run to read it.
# Running one promise's test again is here too, with the rule that keeps
# it honest: the result is kept beside the last run only while that run
# still speaks for this very tree.
unit module IZ4::TUI::Reading;

use IZ4;
use IZ4::Git;
use IZ4::Gate;
use IZ4::Gate::Evidence;
use IZ4::Intent::Document;
use IZ4::CLI::Marks;
use IZ4::CLI::Naming;
use IZ4::CLI::Repository;
use IZ4::TUI::Home;
use IZ4::TUI::Welcome;
use IZ4::TUI::Change::Walk;

#| The home screen for the IZ4 at a path, as the last run left it.
sub home-from(IO::Path $iz4, Int :$lens = 0 --> Home) is export {
    my $doc    = check-doc($iz4);
    my $root   = $iz4.parent;
    my %marks  = mark-states($doc, $root);
    my %files  = evidence-for($doc, $root)<files>;
    my %said   = failures-said(recorded-checks($root));
    my @promises = $doc.invariants.grep(*.id.defined).map(-> $inv {
        promise-of($inv, $doc.domain, %marks, %files, %said);
    });
    my $home = Home.new(:domain($doc.domain // ''), :person(first-name($root)),
                        :foundation-intact($doc.foundation-intact), :@promises,
                        :change(change-standing($root)));
    $home.lens = ($lens max 0) min (@promises.end max 0);
    $home;
}

sub promise-of($inv, $domain, %marks, %files, %said --> ShownPromise) {
    my $test = (%files{$inv.id} // ()).head // '';
    ShownPromise.new(
        name      => short-name($inv.id, $domain // ''),
        id        => $inv.id,
        when      => $inv.when // '',
        always    => $inv.always,
        protects  => $inv.protects // '',
        mark      => %marks{$inv.id} // 'promised',
        test      => $test,
        line      => $inv.line,
        last-line => $inv.last-line // $inv.line,
        detail    => %said{$test} // '',
        exploring => $inv.exploring,
    );
}

#| Whether a staged change of intent waits on the person's yes, or has it
#| and is ready to commit.  Read as the gate reads it, without running
#| the tests: those run when the person reads the change.
sub change-standing(IO::Path $root --> Str) {
    my $gate = try run-gate($root, :staged, :!checks, :approvers(approvers-the-gate-uses()));
    return '' without $gate;
    return '' unless needs-agreement(%( changes => $gate<changes>, protections => $gate<protections> ));
    ($gate<approval><status> // '') eq 'valid' ?? 'signed' !! 'waits';
}

#| What each failed test said when it last ran, by file.
sub failures-said(@checks --> Hash) {
    @checks.grep({ .<outcome> ne 'passed' }).map({ .<file> => (.<detail> // '') }).Hash;
}

#| The person's first name, as Git knows them, to welcome them by.
sub first-name(IO::Path $root --> Str) {
    my ($rc, $out, $) = git($root.add(ROOT-NAME), 'config', 'user.name');
    $rc == 0 ?? ($out.trim.words.head // '') !! '';
}

#| What the welcome may say of a project, from its home screen.
sub greeting-for(Home $home --> Greeting) is export {
    Greeting.new(:domain($home.domain), :person($home.person),
                 :held($home.count('held')), :others($home.promises - $home.count('held')));
}

#| Run the tests that name one promise, and remember the outcome with the
#| last run.  The last run's other results are kept only while it still
#| speaks: the same tree, run with the same test command.  Otherwise this
#| run is all that is remembered.  Returns this run's checks.
sub run-tests-of(IO::Path $iz4, Str $id --> List) is export {
    my $root  = $iz4.parent;
    my $tree  = tree-id($root);
    my $cmd   = check-command-for($iz4, %*ENV<IZ4_CHECK_CMD> // Str);    # chosen as status chooses it
    my @these = run-checks(check-doc($iz4), $root, :$cmd, :only([$id])).List;
    my %ran   = @these.map({ .<file> => True });
    my %last  = last-run($root, :$tree);
    %last     = %() if (%last<cmd> // '') ne ($cmd // '');
    my @kept  = (%last<checks> // ()).grep({ !%ran{.<file>} });
    record-checks($root, (|@kept, |@these), :$tree, :cmd($cmd // ''),
                  :enforcement(%last<enforcement> // %()), :launcher(%last<launcher> // ''));
    @these;
}

#| Run every test that names a promise, and remember the run.
sub run-all-tests(IO::Path $iz4 --> List) is export {
    my $root = $iz4.parent;
    my $cmd  = check-command-for($iz4, %*ENV<IZ4_CHECK_CMD> // Str);
    my @all  = run-checks(check-doc($iz4), $root, :$cmd).List;
    record-checks($root, @all, :cmd($cmd // ''));
    @all;
}
