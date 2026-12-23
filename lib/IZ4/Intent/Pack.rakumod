# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Intent::Pack;

# Starter packs: words to think with.  A pack only suggests.  Nothing here
# writes an IZ4: a person reads these and, with 'iz4 add', says what they
# will promise in their own words.  The words are register.iz4.you's
# (templates/home/pack_saas_essentials.html.ep and
# pack_human_sovereignty.html.ep), so change them there first; never
# reword them here.

constant SAAS-ESSENTIALS is export = (
    %( title    => 'Clear terms',
       when     => 'a customer chooses a plan or is asked to pay',
       always   => 'they can see what they will pay, how often and for what, before they are charged',
       protects => 'a customer\'s informed choice',
       ask      => 'Could anyone be charged for something they never saw priced?',
       test     => 'the amount, how often and what for are shown before every charge is made' ),
    %( title    => 'Fair charges',
       when     => 'a customer is charged',
       always   => 'they are charged what they agreed to, once, and never for a service they no longer have',
       protects => 'a customer\'s money',
       ask      => 'What happens on a retry, a plan change or a payment that half fails?',
       test     => 'a retried payment or a replayed payment message charges once' ),
    %( title    => 'Their data stays theirs',
       when     => 'one customer\'s data is stored, shown or used',
       always   => 'it is never shown to, or used for, anyone else without their say',
       protects => 'each customer\'s privacy',
       ask      => 'Is everything read and written scoped to its own account?',
       test     => 'signed in as one customer, another customer\'s data cannot be read' ),
    %( title    => 'Work is kept',
       when     => 'a plan changes, a payment lapses or the software is changed',
       always   => 'what a customer made is kept, never lost or held back as leverage',
       protects => 'a customer\'s work',
       ask      => 'When a card fails, what happens to what they made?',
       test     => 'after a downgrade or a lapsed payment, what they made is still there and can be taken away' ),
    %( title    => 'Paid means delivered',
       when     => 'a customer is paying',
       always   => 'they get the service they pay for, or are told plainly when they do not',
       protects => 'what a customer paid for',
       ask      => 'If a paid feature stops working, does anyone tell them?',
       test     => 'when a paid feature fails, the customer is shown that it has' ),
    %( title    => 'Free to leave',
       when     => 'a customer wants to go',
       always   => 'they can cancel as easily as they signed up, and take their data with them',
       protects => 'a customer\'s freedom to leave',
       ask      => 'How many steps to cancel? Can they take their data with them?',
       test     => 'cancelling takes no more steps than signing up, and an export holds all their data' ),
    %( title    => 'Deleted means deleted',
       when     => 'a customer asks for their data to be deleted',
       always   => 'it is deleted, and they are told when it is gone',
       protects => 'control over their own data',
       ask      => 'Do backups, logs and copies elsewhere keep it?',
       test     => 'after deletion, their data is gone from every place you keep it, and they are told' ),
);

# Human Sovereignty: for software that puts agents to work for people.
# Advice like any pack, and no part of the foundation, which every IZ4
# carries and no pack can add to.
constant HUMAN-SOVEREIGNTY is export = (
    %( title    => 'Human in control',
       when     => 'an agent acts, or is about to act, on a person\'s behalf',
       always   => 'the human remains in control',
       protects => 'a person\'s say over what is done in their name',
       ask      => 'Can an agent approve its own action, mark its own work done, or carry on after a person says stop?',
       test     => 'an agent cannot approve or finish its own work, and a stop from a person ends the run' ),
    %( title    => 'Agents portable',
       when     => 'an agent is defined, named, moved or run',
       always   => 'agents remain portable',
       protects => 'a person\'s freedom to take their agents elsewhere',
       ask      => 'If a person left tomorrow, could they take their agents, with their instructions and their record?',
       test     => 'an agent\'s definition and record can be taken out in a form another system can read' ),
    %( title    => 'Intelligence replaceable',
       when     => 'a model or a harness does an agent\'s thinking',
       always   => 'intelligence remains replaceable',
       protects => 'a person\'s freedom to change the model or the harness and keep their agents and their work',
       ask      => 'Is a model or a vendor named where a setting should be? What stops working if you change it?',
       test     => 'the same work runs on a second model or harness with nothing changed but a setting' ),
    %( title    => 'Knowledge compounds',
       when     => 'an agent learns something while working for a person',
       always   => 'knowledge compounds for the benefit of the human',
       protects => 'a person\'s ownership of what their work has taught',
       ask      => 'Where does what an agent learnt end up: with the person, or inside a vendor\'s memory?',
       test     => 'what an agent learnt is kept where the person can read it, correct it and take it away' ),
);
