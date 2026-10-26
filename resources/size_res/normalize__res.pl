:- module(normalize__res,
        [
            find_recursive_comp/3,
            init_normalize_queue/3,
            literal_output_comp/15,
            normalize/15,
            normalize_time/15, % EMM
            size_positions/3,
            substitute/4,
            substitute_literal_formal/4
        ], [assertions, resources(inferres_decl), hiord]).

:- doc(author, "Edison Mera").
:- doc(author, "Pedro L@'{o}pez (CiaoPP integration, fixes in 2026)").

:- doc(module, "This file contains the procedures for performing
    normalization.").

:- use_module(library(hiordlib), [maplist/3]).
:- use_module(resources(init_res/builtin_res),
        [
            second_order_predicate/1,
            second_order_predicate_pred_arg/2,
            second_order_predicate_pred_num/3
        ]).
:- use_module(resources(init_res/symtable_res), [literal_property/10]).
:- use_module(resources(top_res/utility_res),
        [
            init_queue/2,
            set_put_queue/3,
            empty_queue/2,
            nonempty_queue/2,
            get_queue/3,
            subterm/2,
            ith_list_element/3,
            member/2,
            compound/1
        ]).
:- use_module(resources(dependency_res/adg_res), [find_adg_field/4]).
:- use_module(resources(dependency_res/position_res),
        [
            pos_litnum/2,
            pos_argnum/2,
            gen_literal_iopos/5,
            new_pos/3
        ]).
:- use_module(resources(size_res/term_size_res), [general_term_size/10]).
:- use_module(resources(size_res/clause_res),
        [
            clause_term_measure/8,
            ith_body_literal/3
        ]).
:- use_module(resources(resources_basic)).

%
%  Initialize the normalization queue.
%
init_normalize_queue(Pos, QHead, QTail) :-
    init_queue(QHead, ITail),
    set_put_queue(ITail, Pos, QTail).

%
%  Insert the predecessors of a position into the normalization queue.
%
insert_normalize_queue(Pos, Adg, QTail, NTail) :-
    find_adg_field(Adg, Pos, pred, EdgeList),
    set_put_queue(QTail, EdgeList, NTail).

% Added by EMM
normalize_time(Exp, QHead, QTail, Approx, BT, ST, Comp, Clause, Key, Adg,
        Gvars, PosSet, ISize, RSize, NExp) :-
    maplist(normalize(QHead, QTail, Approx, BT, ST, Comp, Clause, Key, Adg, Gvars, PosSet, ISize, RSize), Exp, NExp),
    !.
normalize_time(Exp, QHead, QTail, Approx, BT, ST, Comp, Clause, Key, Adg,
        Gvars, PosSet, ISize, RSize, NExp) :-
    normalize(QHead, QTail, Approx, BT, ST, Comp, Clause, Key, Adg,
        Gvars, PosSet, ISize, RSize, Exp, NExp).
% End Added by EMM

:- pred normalize/15 :: term * term * approx * list * list * list
    * clause_ppkey_t * atm * list * term * term * term * term * term * term #
    "Normalize an expression by the sizes in the normalization queue.".
normalize(_QHead, _QTail, _, _, _, _, _, _, _, _, _, _, _, bot, bot) :-
    !.
normalize(QHead, QTail, _, _, _, _, _, _, _, _, _, _, _, Exp, NExp) :-
    Exp \== bot,
    empty_queue(QHead, QTail),
    !,
    ( body_position_in(Exp) ->
        % A position of the body that could not be normalized (nothing
        % defines its size): the expression is unknown. It must not be
        % given to the callers, which would read the position as one
        % of their own.
        NExp = bot
    ; NExp = Exp
    ).
normalize(QHead, QTail, Approx, BT, ST, Comp, ClausePPKey, Key, Adg,
        Gvars, PosSet, ISize, RSize, Exp, NExp) :-
    Exp \== bot,
    nonempty_queue(QHead, QTail),
    get_queue(QHead, Pos, NHead),
    (
        subterm(Pos, Exp) ->
        normalize_pos(Exp, Pos, NHead, QTail, Approx, BT, ST,
            Comp, ClausePPKey, Key, Adg, Gvars, PosSet, ISize, RSize, NExp)
    ;
        normalize(NHead, QTail, Approx, BT, ST, Comp,
            ClausePPKey, Key, Adg, Gvars, PosSet, ISize, RSize, Exp, NExp)
    ).

% Exp contains an argument position of a body literal.
body_position_in(Exp) :-
    nonvar(Exp),
    ( new_pos(LitNum, ArgNum, Exp), integer(LitNum), integer(ArgNum) ->
        LitNum > 0
    ; Exp =.. [_|Args],
      body_position_in_args(Args)
    ).

body_position_in_args([Arg|Args]) :-
    ( body_position_in(Arg) -> true
    ; body_position_in_args(Args)
    ).

%
%  Normalize an expression by the size of a position.
%
normalize_pos(Exp, Pos, QHd, QTl, Approx, BT, ST, Comp, ClausePPKey, Key, Adg,
        Gvars, PosSet, ISize, RSize, NExp) :-
    find_adg_field(Adg, Pos, (mode), +),
    pos_litnum(Pos, 0),
    !,
    pos_argnum(Pos, ArgNum),
    ith_list_element(ArgNum, ISize, Size),
    normalize_size(Exp, Pos, Size, QHd, QTl, Approx, BT, ST,
        Comp, ClausePPKey, Key, Adg, Gvars, PosSet, ISize, RSize, NExp).
normalize_pos(Exp, Pos, QHd, QTl, Approx, BT, ST, Comp, ClausePPKey, Key, Adg,
        Gvars, PosSet, ISize, RSize, NExp) :-
    find_adg_field(Adg, Pos, (mode), +),
    pos_litnum(Pos, LitNum),
    LitNum > 0,
    !,
    clause_term_measure(Approx, BT, ST, ClausePPKey, Key, Pos, Term,
        Measure),
    general_term_size(Measure, Approx, ClausePPKey, Key, BT, ST, Gvars,
        PosSet, Term, Size),
    normalize_size(Exp, Pos, Size, QHd, QTl, Approx, BT, ST,
        Comp, ClausePPKey, Key, Adg, Gvars, PosSet, ISize, RSize, NExp).
normalize_pos(Exp, Pos, QHd, QTl, Approx, BT, ST, Comp, ClausePPKey, Key, Adg,
        Gvars, PosSet, ISize, RSize, NExp) :-
    find_adg_field(Adg, Pos, (mode), -),
    pos_litnum(Pos, LitNum),
    pos_argnum(Pos, ArgNum),
    clause_body(ClausePPKey, Body),
    ith_body_literal(LitNum, Body, LitPPKey),
    lit_ppkey(LitPPKey, Lit, PPKey),
    functor(Lit, F, N),
    ( second_order_predicate(F/N) ->
        (
            second_order_predicate_pred_arg(Lit, Lit1),
            functor(Lit1, F1, N1),
            second_order_predicate_pred_num(Body, LitNum, Num),
            literal_output_comp(F1/N1, Lit, ClausePPKey, Key, PPKey, Num,
                1, Approx, BT, ST, [], Adg, det, [], Size)
        )
    ;
        literal_output_comp(F/N, Lit, ClausePPKey, Key, PPKey, LitNum,
            ArgNum, Approx, BT, ST, Comp, Adg, size, RSize, Size)
    ),
    normalize_size(Exp, Pos, Size, QHd, QTl, Approx, BT, ST,
        Comp, ClausePPKey, Key, Adg, Gvars, PosSet, ISize, RSize, NExp).

%
%  Normalize an expression by a size.
%
normalize_size(_Exp, _Pos, bot, _QHead, _QTail, _Approx, _BT, _ST, _Comp,
        _ClausePPKey, _Key, _Adg, _Gvars, _PosSet, _ISize, _RSize, bot) :-
    !.
normalize_size(Exp, Pos, Size, QHead, QTail, Approx, BT, ST, Comp,
        ClausePPKey, Key, Adg, Gvars, PosSet, ISize, RSize, NExp) :-
    Size \== bot,
    substitute(Exp, Pos, Size, Exp1),
    insert_normalize_queue(Pos, Adg, QTail, NTail0),
    % The positions that occur in Size need not be predecessors of Pos
    % in the argument dependency graph (e.g., the size of a variable
    % that is defined by a body unification is the size of the other
    % side of the unification).
    size_positions(Size, SizePos, []),
    positions_before(SizePos, Pos, Adg, PrevPos),
    set_put_queue(NTail0, PrevPos, NTail),
    normalize(QHead, NTail, Approx, BT, ST, Comp, ClausePPKey, Key,
        Adg, Gvars, PosSet, ISize, RSize, Exp1, NExp).

% The positions that occur in a size expression.
size_positions(Size, PosList, PosList) :-
    var(Size),
    !.
size_positions(Size, [Size|PosList], PosList) :-
    new_pos(LitNum, ArgNum, Size),
    integer(LitNum),
    integer(ArgNum),
    !.
size_positions(Size, PosList, PosList0) :-
    Size =.. [_|Args],
    size_positions_args(Args, PosList, PosList0).

size_positions_args([], PosList, PosList).
size_positions_args([Arg|Args], PosList, PosList0) :-
    size_positions(Arg, PosList, PosList1),
    size_positions_args(Args, PosList1, PosList0).

% The positions of a list whose size is computed before that of Pos
% (so that queuing them cannot make the normalization loop).
positions_before([], _, _, []).
positions_before([P|Ps], Pos, Adg, PrevPos) :-
    ( position_rank(P, Adg, R),
      position_rank(Pos, Adg, RPos),
      R < RPos ->
        PrevPos = [P|PrevPos0]
    ; PrevPos = PrevPos0
    ),
    positions_before(Ps, Pos, Adg, PrevPos0).

% The inputs of the head come first, then the inputs and the outputs of
% each body literal, in order. (The outputs of the head are not used in
% sizes.)
position_rank(Pos, Adg, Rank) :-
    pos_litnum(Pos, LitNum),
    find_adg_field(Adg, Pos, (mode), Mode),
    ( LitNum =:= 0 ->
        Mode == (+),
        Rank = 0
    ; Mode == (+) ->
        Rank is 2*LitNum-1
    ; Mode == (-),
      Rank is 2*LitNum
    ).

% Added by PLG:

:- pred literal_output_comp(LitName, Lit, ClausePPKey, Key, PPKey, LitNum,
        ArgNum, Approx, BT, ST, Component, Adg, PropName, RComp, Comp) # "
Get the output complexity function of a literal in the clause, where:
@var{LitName} is the name/arity of the literal predicate.
@var{LitNum} is the ordinal of the literal in the clause.
@var{ArgNum} is the ordinal of the argument.
@var{BT} is the bottom table, i. e., a table that contains the builtins
with bottom or default cost properties, to inform the user the required
missing cost information that could be readed from assertions (EMM).
@var{ST} is the symbol table.
@var{Component}, @var{Adg}, @var{PropName}, @var{RComp}, @var{Comp}: ...
".
literal_output_comp(LitName, Lit, ClausePPKey, Key, PPKey, LitNum, ArgNum,
        Approx, BT, ST, Component, Adg, PropName, RComp, Comp) :-
    utility_res:member(Component, LitName) ->
    rec_literal_comp(PropName, Adg, LitName, LitNum, ArgNum, RComp, Comp)
    ;
    literal_property(BT, ST, Lit, ClausePPKey, Key, PPKey, LitNum,
        PropName, Approx, LitComp),
    nonrec_literal_comp(LitComp, LitName, LitNum, ArgNum, Comp).

gen_init_generic_comp(resources(Resources), F, A, ArgNum, Pos, Comp) :-
    !,
    gen_init_comp(F, A, ArgNum, Pos, Comp0),
    build_resource_comp(Resources, Comp0, Comp).
gen_init_generic_comp(_Type, F, A, ArgNum, Pos, Comp) :-
    gen_init_comp(F, A, ArgNum, Pos, Comp).

gen_init_comp(F, A, ArgNum, Pos, Comp) :-
    Comp =.. [F, A, ArgNum|Pos].

% End Modified by EMM

rec_literal_comp(Type, Adg, LitName, LitNum, ArgNum, RComp, Comp) :-
    find_recursive_comp(RComp, LitName, Rcomp),
    LitName = F/A,
    ( var(Rcomp) ->
        ( gen_literal_iopos(Adg, LitName, LitNum, (+), Pos),
            gen_init_generic_comp(Type, F, A, ArgNum, Pos, Comp) ) ;
% EMM
        ( ith_list_element(ArgNum, Rcomp, Comp1),
            substitute_literal_formal(A, Comp1, LitNum, Comp) ) ).

%
%  Find the mutual recursive complexity when available.
%
find_recursive_comp([],                       _,       _) :- !.
find_recursive_comp([comp(LitName, Rcomp)|_], LitName, Rcomp) :- !.
find_recursive_comp([comp(Pred, _)|RComp],    LitName, Rcomp) :-
    Pred \== LitName,
    find_recursive_comp(RComp, LitName, Rcomp).

%
%  Substitute the actuals for the formals in the output complexity functions 
%  of a nonrecursive literal.
%

:- check comp nonrec_literal_comp/5 + not_fails.
% rtcheck -- EMM
nonrec_literal_comp([C|_], LitName, LitNum, 1, Comp) :-
    LitName = _/A,
    !,
    substitute_literal_formal(A, C, LitNum, Comp).
nonrec_literal_comp([_|CompList], LitName, LitNum, ArgNum, Comp) :-
    ArgNum > 1,
    ArgNum1 is ArgNum-1,
    nonrec_literal_comp(CompList, LitName, LitNum, ArgNum1, Comp).

%
%  Substitute an actual for a formal in the output complexity function 
%  of a nonrecursive literal.
%
substitute_literal_formal(0, Comp, _,      Comp) :- !.
substitute_literal_formal(A, C,    LitNum, Comp) :-
    A > 0,
    new_pos(0,      A, Pos1),
    new_pos(LitNum, A, Pos2),
    substitute(C, Pos1, Pos2, C1),
    A1 is A-1,
    substitute_literal_formal(A1, C1, LitNum, Comp).

%
%  Substitute all occurrences of a subterm by another subterm.
%
substitute(Term, Var, NTerm, NTerm) :-
    Term == Var,
    !.
substitute(Term, Var, _, Term) :-
    Term \== Var,
    var(Term),
    !.
substitute(Term, Var, _, Term) :-
    Term \== Var,
    atomic(Term),
    !.
substitute(Term, Var, NVar, NTerm) :-
    Term \== Var,
    compound(Term),
    functor(Term,  F, N),
    functor(NTerm, F, N),
    substitute(N, Term, Var, NVar, NTerm).

:- push_prolog_flag(multi_arity_warnings, off).

substitute(0, _Term, _Var, _NVar, _NTerm) :-
    !.
substitute(N, Term, Var, NVar, NTerm) :-
    N > 0,
    arg(N, Term, Arg),
    substitute(Arg, Var, NVar, NArg),
    arg(N, NTerm, NArg),
    N1 is N-1,
    substitute(N1, Term, Var, NVar, NTerm).

:- pop_prolog_flag(multi_arity_warnings).

% Added by EMM

build_resource_comp([],            _Comp, []).
build_resource_comp([_|Resources], Comp,  [Comp|ResourceComps]) :-
    build_resource_comp(Resources, Comp, ResourceComps).

% End Added by EMM
