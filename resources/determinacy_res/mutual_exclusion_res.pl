:- module(mutual_exclusion_res,
        [
            mutual_exclusive_classes/3,
            comparison_op/1,
            failure_prefix/3,
            entered_outside_cluster/4,
            head_input_args/4,
            tested_inputs_independent/5
        ], [assertions, resources(inferres_decl)]).

:- doc(author, "Pedro L@'{o}pez (CiaoPP integration)").
:- doc(author, "Edison Mera (adaptation to resources)").
:- doc(author, "V@'{i}ctor P@'{e}rez").

%
%  This file contains the procedures for classifying the mutually exclusive
%  classes of clauses.
%

:- use_module(library(lists),                            [append/3, length/2]).
:- use_module(resources(solution_res/relation_res),     [fail_clause/1]).
:- use_module(library(compiler/p_unit), [type_of_goal/2]).
:- use_module(resources(init_res/initsystem_basic_res), [clause_type/2]).
:- use_module(resources(size_res/normalize__res),       [substitute/4]).
:- use_module(resources(csp_res/constraint_res),        [arithmetic_op/1]).
:- use_module(resources(top_res/utility_res),
        [member/2, ith_list_element/3]).
:- use_module(resources(resources_basic)).

:- pred mutual_exclusive_classes/3 :: list(clause_key_t) * list(mode_t) * list
    + (not_fails, is_det) #
    "Find the mutually exclusive classes of clauses.".
mutual_exclusive_classes(ClauseKeys, Mode, Classes) :-
    initial_classes(ClauseKeys, IClasses),
    mutual_exclusive_classes(ClauseKeys, Mode, 1, IClasses, Classes).

%
%  Set up the initial empty classes.
%
initial_classes(ClauseKeys, []) :-
    var(ClauseKeys),
    !.
initial_classes(ClauseKeys, [[]|Classes]) :-
    nonvar(ClauseKeys),
    ClauseKeys = [_|Cs],
    initial_classes(Cs, Classes).

%
%  Find the mutually exclusive classes of clauses based on Prolog ordering.
%

:- push_prolog_flag(multi_arity_warnings, off).

mutual_exclusive_classes(ClauseKeys, _, _, _, []) :-
    var(ClauseKeys),
    !.
mutual_exclusive_classes([ClauseKey|Cs], Mode, I, IClasses, Classes) :-
    IClasses = [IC|ICs],
    mutual_exclusive_clauses(Cs, ClauseKey, ICs, IC, Mode, I, NIClass,
        Mutex, In),
    ( (Mutex == 1 ; In == 1) ->
        ( append(IC, [I], NIC),
            Classes = [NIC|Classes1] ) ;
        Classes = Classes1 ),
    I1 is I +1,
    mutual_exclusive_classes(Cs, Mode, I1, NIClass, Classes1).

%
%  Check the mutual exclusion of a clause and its sucessors.
%
mutual_exclusive_clauses(ClauseKeys, _, _, _, _, _, [], 1, 1) :-
    var(ClauseKeys),
    !.
mutual_exclusive_clauses([ClauseKey|Cs], ClauseKey0, IClasses, IClass, Mode,
        I, [NIC|NIClasses], Mutex, In) :-
    IClasses = [IC|ICs],
    ( mutual_exclusive_clause(ClauseKey0, ClauseKey, Mode) ->
        ( Mutex1 = 1, /* Clause & C are mutually exclusive */
            In1 = 1,
            NIC = IC ) ;
        ( Mutex1 = 0,
            ( set_inclusion(IClass, IC) ->
                In1 = 0 ; /* Class IClass contained in IC */
                In1 = 1 ),
            append(IC, [I], NIC) ) ), /* Put Clause in the same class as C */
    mutual_exclusive_clauses(Cs, ClauseKey0, ICs, IClass, Mode, I, NIClasses,
                             Mutex2, In2),
    Mutex is Mutex1*Mutex2,
    In is In1*In2.

:- pred mutual_exclusive_clause/3 :: clause_ppkey_t * clause_ppkey_t *
    list(mode_t) + is_det # "Check if clauses C1 & C2
    are mutually exclusive. It is true if C1 contains a cut (!) or
    the input arguments of C1 and C2 are not unifiable.".
mutual_exclusive_clause(C1, C2, Mode) :-
    mutual_exclusive_clause1(C1, C2, Mode).

:- pred mutual_exclusive_clause1/3 :: clause_ppkey_t * clause_ppkey_t *
    list(mode_t) + is_det.
mutual_exclusive_clause1(C1, C2, Mode) :-
    ( (fail_clause(C1) ; fail_clause(C2)) ->
        true
    ; /* At least one of the clauses fails */
        clause_key(C1, PPC1, _),
        clause_key(C2, PPC2, _),
        mutual_exclusive_clause2(PPC1, PPC2, Mode) ).

:- pred mutual_exclusive_clause2/3 :: clause_ppkey_t * clause_ppkey_t
    * list(mode_t) + is_det.
mutual_exclusive_clause2(C1, C2, Mode) :-
    ( cut_clause(C1) ->
        true ; /* C1 contains a cut */
        mutual_exclusive_clause3(C1, C2, Mode) ).

:- pred mutual_exclusive_clause3/3 :: clause_ppkey_t * clause_ppkey_t
    * list(mode_t) + is_det.
mutual_exclusive_clause3(C1, C2, Mode) :-
    copy_term(C1, T1),
    clause_head(T1, H1),
    input_term(Mode, H1, 1, I1),
    copy_term(C2, T2),
    clause_head(T2, H2),
    input_term(Mode, H2, 1, I2),
    ( non_unifiable(I1, I2) ->
        true ; /* heads are not unifiable */
        ( mutual_exclusive_clause4(I1, I2, T1, T2) ->
            true ;
            (mutual_exclusive_clause5(I1, I2, T1, T2)) ) ).

mutual_exclusive_clause4([A1|I1], [A2|I2], C1, C2) :-
    number(A1),
    var(A2), !,
    ( mutual_exclusive_clause_number(C2, A2, 'arithmetic:=:='(A2, A1))
    -> true
    ; mutual_exclusive_clause4(I1, I2, C1, C2) ).
mutual_exclusive_clause4([A1|I1], [A2|I2], C1, C2) :-
    number(A2),
    var(A1), !,
    ( mutual_exclusive_clause_number(C1, A1, 'arithmetic:=:='(A1, A2))
    -> true
    ; mutual_exclusive_clause4(I1, I2, C1, C2) ).
mutual_exclusive_clause4([A1|I1], [A2|I2], C1, C2) :-
    atom(A1),
    var(A2), !,
    ( mutual_exclusive_clause_number(C2, A2, 'arithmetic:=:='(A2, A1))
    -> true
    ; mutual_exclusive_clause4(I1, I2, C1, C2) ).
mutual_exclusive_clause4([A1|I1], [A2|I2], C1, C2) :-
    atom(A2),
    var(A1), !,
    ( mutual_exclusive_clause_number(C1, A1, 'arithmetic:=:='(A1, A2))
    -> true
    ; mutual_exclusive_clause4(I1, I2, C1, C2) ).
mutual_exclusive_clause4([_|I1], [_|I2], C1, C2) :-
    mutual_exclusive_clause4(I1, I2, C1, C2).

mutual_exclusive_clause5(I1, I2, C1, C2) :-
    variable_set(I1, [], V1),
    length(V1, L1),
    variable_set(I2, [], V2),
    length(V2, L2),
    L1 == L2,
    list_substitute(V2, V1, I2, I3),
    I1 == I3, !,
    list_substitute(V2, V1, C2, C3),
    mutual_exclusive_clauses5(V1, C1, C3).

mutual_exclusive_clauses5([V|_], C1, C2) :-
    get_comparison_literal(C1, V, L1),
    mutual_exclusive_clause_number(C2, V, L1),
    !.
mutual_exclusive_clauses5([_|V1], C1, C2) :-
    mutual_exclusive_clauses5(V1, C1, C2).

variable_set([],     V, V).
variable_set([I|Is], V, NV) :-
    variable_set1(I, V, V1),
    variable_set(Is, V1, NV).

variable_set1(I, V, V1) :-
    var(I), !,
    ( utility_res:member(V, I) ->
        V1 = V;
        V1 = [I|V] ).
variable_set1(I, V, V) :-
    atomic(I), !.
variable_set1(I, V, NV) :-
    functor(I, _, A),
    variable_set1(A, I, V, NV).

variable_set1(0, _, V, V).
variable_set1(A, I, V, NV) :-
    A > 0,
    arg(A, I, Arg),
    variable_set1(Arg, V, V1),
    A1 is A -1,
    variable_set1(A1, I, V1, NV).

:- pop_prolog_flag(multi_arity_warnings).

list_substitute([],       [],       T,  T).
list_substitute([V1|V1s], [V2|V2s], T1, T2) :-
    substitute(T1, V1, V2, T12),
    list_substitute(V1s, V2s, T12, T2).

get_comparison_literal(C, V, L) :-
    clause_type(C, rule),
    C = (_ :- Body),
    get_comparison_literal1(Body, V, L).

get_comparison_literal1((LitPPKey, Body), V, L) :-
    !,
    lit_ppkey(LitPPKey, Lit, _PPKey),
    (
        functor(Lit, F, A),
        comparison_op(F/A),
        convert_op(Lit, V, L) ->
        true
    ;
        get_comparison_literal1(Body, V, L)
    ).
get_comparison_literal1(LitPPKey, V, L) :-
    lit_ppkey(LitPPKey, Lit, _PPKey),
    functor(Lit, F, A),
    comparison_op(F/A),
    convert_op(Lit, V, L).

%
mutual_exclusive_clause_number(Clause, Var, Expr) :-
    clause_type(Clause, rule),
    Clause = (_ :- Body),
    mutual_exclusive_body_number(Body, Var, Expr).

mutual_exclusive_body_number((LitPPKey, Body), Var, Expr) :-
    !,
    lit_ppkey(LitPPKey, Lit, _PPKey),
    functor(Lit, F, A),
    mutual_allowable_op((F/A)),
    ( mutual_exclusive_literal_number(Lit, Var, Expr) ->
        true ;
        mutual_exclusive_body_number(Body, Var, Expr) ).
mutual_exclusive_body_number(LitPPKey, Var, Expr) :-
    lit_ppkey(LitPPKey, Lit, _PPKey),
    functor(Lit, F, A),
    mutual_allowable_op((F/A)),
    mutual_exclusive_literal_number(Lit, Var, Expr).

mutual_exclusive_literal_number(Lit, Var, Expr) :-
    functor(Lit,  F1, A1),
    functor(Expr, F2, A2),
    ( (comparison_op((F1/A1)), convert_op(Lit, Var, NLit)) ->
        ( functor(NLit, F3, A3),
            comparable_op((F3/A3), (F2/A2), Sign),
            ( Sign > 0 ->
                mutual_exclusive_number(NLit, Expr) ;
                mutual_exclusive_number(Expr, NLit) ) ) ).

convert_op('term_compare:=='(E1, E2), Var, 'arithmetic:=:='(E1, E2)) :-
    E1 == Var, !.
convert_op('term_compare:=='(E1, E2), Var, 'arithmetic:=:='(E2, E1)) :-
    E2 == Var, !.
convert_op('term_compare:\\=='(E1, E2), Var, 'arithmetic:=\\='(E1, E2))
:- E1 == Var, !.
convert_op('term_compare:\\=='(E1, E2), Var, 'arithmetic:=\\='(E2, E1))
:- E2 == Var, !.
convert_op(Lit, Var, Lit) :-
    arg(1, Lit, Arg),
    Arg == Var, !.
convert_op(Lit, Var, NLit) :-
    arg(2, Lit, Arg),
    Arg == Var,
    functor(Lit,  F, A),
    functor(NLit, F, A),
    arg(1, NLit, Arg),
    arg(1, Lit,  Arg1),
    arg(2, NLit, Arg1).

mutual_allowable_op(Op) :-
    comparison_op(Op).
mutual_allowable_op((is) /2).
mutual_allowable_op(('term_basic:functor') /3).
mutual_allowable_op(('term_basic:arg') /3).
mutual_allowable_op(('term_typing:atomic') /1).
mutual_allowable_op(('term_typing:atom') /1).
mutual_allowable_op(('term_typing:number') /1).
mutual_allowable_op(('term_typing:integer') /1).
mutual_allowable_op(('term_typing:float') /1).
mutual_allowable_op((true) /0).
mutual_allowable_op((!) /0).

comparison_op(Op) :-
    arithmetic_op(Op).
comparison_op(('term_compare:==') /2).
comparison_op(('term_compare:\\==') /2).

comparable_op(('arithmetic:>') /2,    ('arithmetic:=:=') /2,  1).
comparable_op(('arithmetic:=:=') /2,  ('arithmetic:>') /2,    -1).
comparable_op(('arithmetic:>=') /2,   ('arithmetic:=:=') /2,  1).
comparable_op(('arithmetic:=:=') /2,  ('arithmetic:>=') /2,   -1).
comparable_op(('arithmetic:<') /2,    ('arithmetic:=:=') /2,  1).
comparable_op(('arithmetic:=:=') /2,  ('arithmetic:<') /2,    -1).
comparable_op(('arithmetic:=<') /2,   ('arithmetic:=:=') /2,  1).
comparable_op(('arithmetic:=:=') /2,  ('arithmetic:=<') /2,   -1).
comparable_op(('arithmetic:=\\=') /2, ('arithmetic:=:=') /2,  1).
comparable_op(('arithmetic:=:=') /2,  ('arithmetic:=\\=') /2, -1).
comparable_op(('arithmetic:=:=') /2,  ('arithmetic:=:=') /2,  1).
comparable_op(('arithmetic:=:=') /2,  ('arithmetic:=:=') /2,  -1).
comparable_op(('arithmetic:>') /2,    ('arithmetic:<') /2,    1).
comparable_op(('arithmetic:<') /2,    ('arithmetic:>') /2,    -1).
comparable_op(('arithmetic:>=') /2,   ('arithmetic:<') /2,    1).
comparable_op(('arithmetic:<') /2,    ('arithmetic:>=') /2,   -1).
comparable_op(('arithmetic:>') /2,    ('arithmetic:=<') /2,   1).
comparable_op(('arithmetic:=<') /2,   ('arithmetic:>') /2,    -1).
comparable_op(('arithmetic:>=') /2,   ('arithmetic:=<') /2,   1).
comparable_op(('arithmetic:=<') /2,   ('arithmetic:>=') /2,   -1).

mutual_exclusive_number(
        'arithmetic:>'(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 >= E4.
mutual_exclusive_number(
        'arithmetic:>='(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 > E4.
mutual_exclusive_number(
        'arithmetic:<'(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 =< E4.
mutual_exclusive_number(
        'arithmetic:=<'(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 < E4.
mutual_exclusive_number(
        'arithmetic:=\\='(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 =:= E4.
mutual_exclusive_number(
        'arithmetic:=:='(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 =\= E4.
mutual_exclusive_number(
        'arithmetic:>'(E1, E2),
        'arithmetic:<'(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 >= E4.
mutual_exclusive_number(
        'arithmetic:>='(E1, E2),
        'arithmetic:<'(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 >= E4.
mutual_exclusive_number(
        'arithmetic:>'(E1, E2),
        'arithmetic:=<'(E3, E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 >= E4.
mutual_exclusive_number(
        'arithmetic:>='(E1, E2),
        'arithmetic:=<'(E3=<E4)) :-
    E1 == E3,
    number(E2),
    number(E4),
    !,
    E2 > E4.
mutual_exclusive_number(
        'arithmetic:=\\='(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    atom(E2),
    atom(E4),
    !,
    E2 == E4.
mutual_exclusive_number(
        'arithmetic:=:='(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    atom(E2),
    atom(E4),
    !,
    E2 \== E4.
mutual_exclusive_number(
        'arithmetic:>'(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    var(E2),
    var(E4),
    !,
    E2 == E4.
mutual_exclusive_number(
        'arithmetic:<'(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    var(E2),
    var(E4),
    !,
    E2 == E4.
mutual_exclusive_number(
        'arithmetic:=\\='(E1, E2),
        'arithmetic:=:='(E3, E4)) :-
    E1 == E3,
    var(E2),
    var(E4),
    !,
    E2 == E4.
mutual_exclusive_number(
        'arithmetic:>'(E1, E2),
        'arithmetic:<'(E3, E4)) :-
    E1 == E3,
    var(E2),
    var(E4),
    !,
    E2 == E4.
mutual_exclusive_number(
        'arithmetic:>='(E1, E2),
        'arithmetic:<'(E3, E4)) :-
    E1 == E3,
    var(E2),
    var(E4),
    !,
    E2 == E4.
mutual_exclusive_number(
        'arithmetic:>'(E1, E2),
        'arithmetic:=<'(E3, E4)) :-
    E1 == E3,
    var(E2),
    var(E4),
    !,
    E2 == E4.

%
%  Test if a clause contains a cut.
%
cut_clause(C) :-
    clause_type(C, rule),
    C = (_ :- Body),
    cut_body(Body).

cut_body((LitPPKey, Body)) :-
    !,
    ( lit_ppkey(LitPPKey, (!), _) ->
        true ;
        cut_body(Body) ).
cut_body(LitPPKey) :-
    lit_ppkey(LitPPKey, (!), _).

%  Check if two terms are not unifiable.
%
non_unifiable(C, C) :- !, fail.
non_unifiable(_, _).

%
%  Get the input arguments of an atom based on its mode.
% 
input_term([],       _,    _, []).
input_term([+|Mode], Term, I, [Arg|Is]) :-
    arg(I, Term, Arg),
    I1 is I +1,
    input_term(Mode, Term, I1, Is).
input_term([-|Mode], Term, I, Is) :-
    I1 is I +1,
    input_term(Mode, Term, I1, Is).

%
%  Test if a set is included in another set.
%
set_inclusion([],     _).
set_inclusion([E|S1], S2) :-
    ( utility_res:member(S2, E) ->
        set_inclusion(S1, S2) ).

% ---------------------------------------------------------------------------
% Failure costs of the clauses of other clusters ([TOPLAS93], p. 856)

:- pred failure_prefix(Body, DetMutex, Prefix) # "@var{Prefix} is the
   part of the clause body @var{Body} that is run before the clause can
   be excluded by the mutual exclusion of its predicate: the body up to
   its last cut or test. A clause that is entered and does not get past
   @var{Prefix} costs at most its head and @var{Prefix}. @var{Prefix} is
   @tt{true} if the body has no cut or test, or if nothing before them
   can fail (only cuts): then a clause that is entered is not excluded.
   @var{DetMutex} is @tt{yes} when the classes come from the
   @tt{mut_exclusive} of the determinism analysis, whose tests may also
   be unifications.".

failure_prefix(Body, DetMutex, Prefix) :-
    body_literals(Body, Lits),
    last_exclusion_literal(Lits, DetMutex, 1, 0, N),
    length(PLits, N),
    append(PLits, _, Lits),
    ( only_cuts(PLits) -> Prefix = true
    ; literals_body(PLits, Prefix)
    ).

only_cuts([]).
only_cuts([LitPPKey|Lits]) :-
    lit_ppkey(LitPPKey, Lit, _),
    ( Lit == ! ; Lit == true ), !,
    only_cuts(Lits).

body_literals((LitPPKey, Body), [LitPPKey|Lits]) :- !,
    body_literals(Body, Lits).
body_literals(LitPPKey, [LitPPKey]).

literals_body([], true).
literals_body([L], L) :- !.
literals_body([L|Ls], (L, B)) :- literals_body(Ls, B).

last_exclusion_literal([], _, _, N, N).
last_exclusion_literal([LitPPKey|Lits], DetMutex, I, N0, N) :-
    lit_ppkey(LitPPKey, Lit, _),
    ( exclusion_literal(Lit, DetMutex) -> N1 = I ; N1 = N0 ),
    I1 is I + 1,
    last_exclusion_literal(Lits, DetMutex, I1, N1, N).

% A literal at which a clause can be excluded: a cut, a test of the
% mutual exclusion analysis, and the tests of the determinism analysis.
exclusion_literal(Lit, _) :- var(Lit), !, fail.
exclusion_literal(!, _) :- !.
exclusion_literal(fail, _) :- !.
exclusion_literal('basiccontrol:fail', _) :- !.
exclusion_literal('basiccontrol:false', _) :- !.
exclusion_literal(Lit, DetMutex) :-
    functor(Lit, F, A),
    ( mutual_allowable_op(F/A), F/A \== (is)/2, F/A \== (true)/0 -> true
    ; atom(F), atom_concat('term_typing:', _, F) -> true
    ; DetMutex == yes, det_test_op(F/A) ).

det_test_op('term_basic:='/2).
det_test_op('term_basic:\\='/2).
det_test_op('term_compare:@<'/2).
det_test_op('term_compare:@>'/2).
det_test_op('term_compare:@=<'/2).
det_test_op('term_compare:@>='/2).
det_test_op('term_basic:functor'/3).
det_test_op('term_basic:arg'/3).

:- pred entered_outside_cluster(ClauseKeys, Mode, Cluster, J) # "Clause
   number @var{J}, which is not in @var{Cluster}, may be entered (its
   head unified, and not pruned by a cut) in a run in which the clauses
   that get past their exclusion point are in @var{Cluster}. It is not
   when its input arguments do not unify with those of any clause of the
   cluster, or when every clause of the cluster comes before it and has
   a cut. In a run in which no clause gets past its exclusion point, the
   cluster of the last clause entered has none of these.".

entered_outside_cluster(ClauseKeys, Mode, Cluster, J) :-
    nth_clause(ClauseKeys, 1, J, CJ),
    \+ utility_res:member(Cluster, J),
    unifiable_head_in_cluster(Cluster, ClauseKeys, Mode, CJ),
    not_pruned_by_cluster(Cluster, ClauseKeys, J).

% Some clause of the cluster has input arguments that unify with those
% of the clause CJ.
unifiable_head_in_cluster(Cluster, ClauseKeys, Mode, CJ) :-
    in_cluster(Cluster, K),
    ith_list_element(K, ClauseKeys, CK),
    \+ non_unifiable_heads(CK, CJ, Mode),
    !.

% Some clause of the cluster comes after clause J or has no cut.
not_pruned_by_cluster(Cluster, ClauseKeys, J) :-
    in_cluster(Cluster, K),
    \+ ( K < J, ith_list_element(K, ClauseKeys, CK),
         clause_key(CK, PPCK, _), cut_clause(PPCK) ),
    !.

nth_clause(ClauseKeys, _, _, _) :- var(ClauseKeys), !, fail.
nth_clause([C|_], J, J, C).
nth_clause([_|Cs], J0, J, C) :- J1 is J0 + 1, nth_clause(Cs, J1, J, C).

in_cluster([K|_], K).
in_cluster([_|Ks], K) :- in_cluster(Ks, K).

non_unifiable_heads(C1, C2, Mode) :-
    clause_key(C1, PPC1, _),
    clause_key(C2, PPC2, _),
    copy_term(PPC1, T1), clause_head(T1, H1), input_term(Mode, H1, 1, I1),
    copy_term(PPC2, T2), clause_head(T2, H2), input_term(Mode, H2, 1, I2),
    non_unifiable(I1, I2).

:- pred head_input_args(ClauseKeys, Mode, J, Inputs) # "@var{Inputs} are
   the input arguments of the head of clause number @var{J}, in the order
   of its input sizes.".

head_input_args(ClauseKeys, Mode, J, Inputs) :-
    ith_list_element(J, ClauseKeys, CJ),
    clause_key(CJ, PPC, _),
    copy_term(PPC, T),
    clause_head(T, H),
    input_term(Mode, H, 1, Inputs).

:- pred tested_inputs_independent(ClauseKeys, Mode, DetMutex, J, Tested)
   # "The cost of the failure prefix of clause number @var{J} (its whole
   body if it always fails) does not depend on the sizes of its input
   arguments at the positions @var{Tested} (whose sizes come from body
   tests): those head variables, and the variables linked to them by the
   builtins of the prefix, do not occur in its calls to other
   predicates.".

tested_inputs_independent(ClauseKeys, Mode, DetMutex, J, Tested) :-
    ith_list_element(J, ClauseKeys, CJ),
    clause_key(CJ, PPC, _),
    copy_term(PPC, T),
    clause_head(T, H),
    input_term(Mode, H, 1, Inputs),
    tested_vars(Tested, Inputs, 1, Vars0),
    ( clause_type(T, rule) ->
        T = (_ :- Body),
        ( fail_clause(CJ) -> Prefix = Body
        ; failure_prefix(Body, DetMutex, Prefix)
        ),
        ( Prefix == true -> true
        ; body_literals(Prefix, LitPPKeys),
          literals_of(LitPPKeys, Lits),
          split_builtins(Lits, Builtins, Calls),
          linked_vars(Builtins, Vars0, Vars),
          \+ ( member_lit(Calls, Call), occurs_any(Vars, Call) )
        )
    ; true
    ).

tested_vars([], _, _, []).
tested_vars([P|Ps], Inputs, _, [V|Vs]) :-
    ith_list_element(P, Inputs, V),
    tested_vars(Ps, Inputs, _, Vs).

literals_of([], []).
literals_of([LitPPKey|Ls], [Lit|Lits]) :-
    lit_ppkey(LitPPKey, Lit, _),
    literals_of(Ls, Lits).

split_builtins([], [], []).
split_builtins([L|Ls], Bs, Cs) :-
    ( ( L == ! ; type_of_goal(builtin(_), L) ) ->
        Bs = [L|Bs1], Cs = Cs1
    ; Bs = Bs1, Cs = [L|Cs1]
    ),
    split_builtins(Ls, Bs1, Cs1).

% The variables of a builtin that contains a linked variable are linked
% too (L = [_|T] links T to L), up to a fixpoint.
linked_vars(Builtins, Vars0, Vars) :-
    ( member_lit(Builtins, B), occurs_any(Vars0, B),
      varset_of(B, BVs), new_var(BVs, Vars0, V) ->
        linked_vars(Builtins, [V|Vars0], Vars)
    ; Vars = Vars0
    ).

new_var([V|_], Vars, V) :- \+ var_in(Vars, V), !.
new_var([_|Vs], Vars, V) :- new_var(Vs, Vars, V).

var_in([W|_], V) :- W == V, !.
var_in([_|Ws], V) :- var_in(Ws, V).

occurs_any(Vars, T) :- varset_of(T, TVs), member_lit(TVs, V), var_in(Vars, V), !.

member_lit([X|_], X).
member_lit([_|Xs], X) :- member_lit(Xs, X).

varset_of(T, Vs) :- varset_of_(T, [], Vs0), reverse_(Vs0, [], Vs).
varset_of_(T, Acc, Vs) :- var(T), !, ( var_in(Acc, T) -> Vs = Acc ; Vs = [T|Acc] ).
varset_of_(T, Acc, Vs) :- atomic(T), !, Vs = Acc.
varset_of_(T, Acc, Vs) :- T =.. [_|As], varset_list(As, Acc, Vs).
varset_list([], Acc, Acc).
varset_list([A|As], Acc, Vs) :- varset_of_(A, Acc, Acc1), varset_list(As, Acc1, Vs).
reverse_([], R, R).
reverse_([X|Xs], A, R) :- reverse_(Xs, [X|A], R).
