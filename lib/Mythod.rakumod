use	nqp;

# From https://github.com/rakudo/rakudo/blob/main/src/Raku/Grammar.nqp -- see below for line numbers
#grammar	Mythod is Raku::Grammar {
role	Mythod {
    # Line 1050
    token routine-mythod    { mythod}
    # Lines 4106-4110
    token routine-declarator:sym<mythod> {
        <.routine-mythod>
        <.end-keyword>
        <mythod-def=.key-origin('mythod-def', 'mythod')>
    }
    # Lines 4189-4214
    rule mythod-def($declarator) {
        :my $*BORG := {};
        :my $*IN-DECL := $declarator;
        :my $*BLOCK;
        <.enter-block-scope(nqp::tclc($declarator))>
        $<specials>=[<[ ! ^ ]>?]<deflongname('has')>?
        {
            if nqp::istype($*BLOCK, self.actions.r('ParseTime')) {
                $*BLOCK.to-parse-time($*R, $*CU.context);
            }
        }
        {
            # Declare self early for attribute parameters
            $*R.declare-lexical($/.actions.r('VarDeclaration', 'Implicit', 'Self').new)
        }
        [ '(' <signature(1, :ON-ROUTINE(1))> ')' ]?
        <trait($*BLOCK)>* :!s
        { if $<signature> { $*BLOCK.replace-signature($<signature>.ast); } }
        { $*R.create-scope-implicits(); }
        { $*IN-DECL := ''; }
        [
          || <onlystar>
          || <blockoid>
        ]
        <.leave-block-scope>
    }
}

# From https://github.com/rakudo/rakudo/blob/main/src/Raku/Actions.nqp
#class	Mythod::Actions is Raku::Actions {
role	Mythod::Actions {
    # Lines 2781-2808
    method mythod-def($/) {
        my $mythod := $*BLOCK;

        # Handle localizations for BUILD, TWEAK, ACCEPTS, etc
        if $mythod.name.simple-identifier -> $name {
            my $sys-name := $/.system2str($name);
            $mythod.replace-name(Nodify('Name').from-identifier($sys-name))
              unless $sys-name eq $name;
        }

        if $<specials> {
            my $specials := ~$<specials>;
            if $specials eq '^' {
                $mythod.set-meta(1);
            }
            elsif $specials eq '!' {
                $mythod.set-private(1);
            }
        }
        $mythod.replace-body($<onlystar>
          ?? Nodify('OnlyStar').new
          !! $<blockoid>.ast
        );
        # Entering scope again to ensure implicits are attached to the mythod
        $*R.enter-scope($mythod);
        self.attach: $/, $mythod;
        $*R.leave-scope;
    }
}

use Slangify Mythod, Mythod::Actions;
