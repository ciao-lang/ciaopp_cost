:- module(comp_diff_equ_res,
        [
            solve_complexity_equ/7,
            solve_time_complexity_equ/8, % EMM
            solve_one_index_comp_diff_equ/11
        ], [assertions, resources(inferres_decl), hiord]).

% TODO: Duplicated module? resources(size_res/size_diff_equ_res)

:- doc(author, "Pedro L@'{o}pez (lower bounds, CiaoPP integration, fixes in 2026)").
:- doc(author, "Edison Mera (resources version)").

:- doc(module, "This file contains the programs for solving the
    complexity difference equations.").

:- use_module(library(hiordlib), [maplist/3]).
:- use_module(library(aggregates), [findall/3]).
:- use_module(library(between), [between/3]).
:- use_module(resources(determinacy_res/mutual_exclusion_res),
        [entered_outside_cluster/4, head_input_args/4,
         tested_inputs_independent/5]).
:- use_module(resources(dependency_res/dependency__res), [det_mutex/2]).
:- use_module(library(llists),                         [append/2, transpose/2]).
:- use_module(library(lists),                          [append/3]).
:- use_module(ciaopp(preprocess_flags),                [current_pp_flag/2]).
:- use_module(resources(algebraic_res/algebraic__res), [add_expr/3]).
:- use_module(resources(algebraic_res/maxmin_res), [minimum/3]).
:- use_module(resources(init_res/symtable_res),        [find_symbol_field/4]).
:- use_module(resources(top_res/utility_res),
        [
            ith_list_element/3,
            member/2
        ]).
:- use_module(resources(size_res/normalize__res),        [substitute/4]).
:- use_module(resources(algebraic_res/general_form_res), [general_form/2]).
:- use_module(resources(algebraic_res/normal_form_res),  [normal_form/2]).
:- use_module(resources(algebraic_res/simpl_form_res),   [simplification/2]).
:- use_module(resources(size_res/size_diff_equ_res),
        [
            input_sizes/3,
            construct_comp_equs/4,
            classify_equs/3,
            abnormal_equs/2,
            indirect_recursion/2,
            indirect_recursion_expr/2,
            solve_comp_non_diff_equs/3,
            exprs_one_index_reducible/6,
            solve_two_indices_diff_equs/5,
            boundary_condition_one_index_reducible/4,
            boundary_condition_two_indices_reducible/4,
            replace_values_in_equs/4,
            exprs_two_indices_reducible/5,
            adjust_pos/2,
            reduce_two_indices_exprs/6,
            boundary_conds/2,
            min_unifiable_term_size/6,
            real_pos/4,
            min_unifiable_term_size1/5,
            solve_general_linear_case/9
        ]).
:- use_module(resources(size_res/size__res), [up_low_approximation_expr/4]).
:- use_module(resources(diff_equation_res/diff_equ_res)).
:- use_module(resources(diff_equation_res/product_res)).
:- use_module(resources(resources_basic)).

%
%  Solve the complexity equation for a predicate.
%  Size is the size functions for the clauses of the predicate;
%  while SIZE is the computed size functions for the predicate.
%
% Commented out by PLG (25-Mar-97)
%% solve_complexity_equ(Pred,ST,_,Comp,Size,Sol) :-
%%      find_symbol_field(ST,Pred,size,SIZE),
%%      find_symbol_field(ST,Pred,(mode),Mode),
%%      (inconsistent_sizes(Mode,SIZE) ->
%%              Sol1 = inf;     % size functions for the pred undefined 
%%              (construct_clause_complexity_equs(Pred,ST,Size,Comp,ClauseEqu),
%%               (mutual_exclusive_complexity(Pred,ST,ClauseEqu,ClassEqu) ->
%%                      solve_comp_equs(ST,Pred,ClassEqu,Sol1);
%%                      Sol1 = inf))),  % sizes in cluster inconsistent 
%%      simplification(Sol1,Sol).

% Added by EMM

:- comp solve_time_complexity_equ/8 + not_fails.
% FailComplexities: for each clause, the cost vector of a run of the
% clause that does not get past its exclusion point (none for the lb).
solve_time_complexity_equ(Complexities, FailComplexities, Pred, Bound, ST,
        Comp, Size, Sol) :-
    transpose(Complexities, ComplexitiesTrans),
    ( FailComplexities == none ->
        none_list(ComplexitiesTrans, FailComplexitiesTrans)
    ; transpose(FailComplexities, FailComplexitiesTrans)
    ),
    solve_resource_complexity_equ_trans(ComplexitiesTrans,
        FailComplexitiesTrans, Pred, Bound, ST, Comp, Size, Sol).

none_list([], []).
none_list([_|Xs], [none|Ns]) :- none_list(Xs, Ns).

solve_resource_complexity_equ_trans([], [], _Pred, _Bound, _ST, _Comp, _Size,
        []).
solve_resource_complexity_equ_trans([Complexity|Complexities],
        [FailComplexity|FailComplexities], Pred, Bound, ST, Comp, Size,
        [Sol|Sols]) :-
    solve_complexity_equ_(Pred, Bound, ST, Comp, Complexity, FailComplexity,
        Size, Sol),
    solve_resource_complexity_equ_trans(Complexities, FailComplexities, Pred,
        Bound, ST, Comp, Size, Sols).
% End Added by EMM

% Added by PLG (25-Mar-97)

:- comp solve_complexity_equ/7 + not_fails. % rtcheck -- EMM

solve_complexity_equ(Pred, Bound, ST, Comp, Complexity, Size, Sol) :-
    solve_complexity_equ_(Pred, Bound, ST, Comp, Complexity, none, Size, Sol).

solve_complexity_equ_(Pred, Bound, ST, _, Complexity, FailComplexity, Size,
        Sol) :-
    find_symbol_field(ST, Pred, size,   SIZE),
    find_symbol_field(ST, Pred, (mode), Mode),
    (
        inconsistent_sizes(Mode, SIZE) ->
        Sol1 = inf
    ;
        up_low_construct_clause_complexity_equs(Pred, Bound, ST, Size,
            Complexity, FailComplexity, Sol1)
    ),
    simplification(Sol1, Sol).

%% up_low_construct_clause_complexity_equs(Pred,ST,Size,Complexity,Sol1)
%% 
%% Pred: predicate/arity.
%% ST: symbol table.
%% Size: size relations corresponding to clauses. A list per
%% predicate, each item is another list (one per clause).  
%%       Eg. [[0,0],[$(0,1),q(2,2,$(0,1)-1)+1]]
%% q(2,2,$(0,1)-1) means the size of the second (output) argument of
%% q/2 for an input of size $(0,1)-1.
%% The first argument is the arity, the second is the output position
%% to which the size refers to. This syntax is interpreted slightly
%% different in the context of time-(complexity) analysis.
%% Complexity: Eg. [1,q(2,1,$(0,1)-1)+1]
%% q(2,1,$(0,1)-1) means the cost (time) of the predicate q/2 for an
%% input of size $(0,1)-1. The first argument is the predicate arity, the second
%% is irrelevant, and is always 1.
%% Sol1: solution $(0,1)+1.
%% 
%% The previous data correspond to the following predicate.
%% 
%% :- entry(p(X,Y), [ground(X),list(X),var(Y)]).
%% 
%% p([],[]).
%% p([X|Y], [X1|Y1]):- X1 is X + 1, p(Y, Y1). 
%% p([X|Y], [X1|Y1]):- X1 is X + 7, q(Y, Y1). 
%% 
%% q([],[]). 
%% q([X|Y], [X1|Y1]):- X1 is X + 2, q(Y, Y1).


up_low_construct_clause_complexity_equs(Pred, Bound, ST, Size, Complexity,
        FailComplexity, Sol1) :-
    construct_clause_complexity_equs(Pred, ST, Size, Complexity,
        ClauseEqu),
    ( FailComplexity == none ->
        FailEqu = none
    ; construct_clause_complexity_equs(Pred, ST, Size, FailComplexity,
            FailEqu)
    ),
    (
        Bound == lower ->
        find_symbol_field(ST, Pred, measure, _Measure),
        solve_comp_equs(ST, Pred, ClauseEqu, none, Bound, Sol1)
    ;
        Bound == upper,
        (
            mutual_exclusive_complexity(Pred, ST, ClauseEqu, FailEqu,
                ClassEqu)
        -> solve_comp_equs(ST, Pred, ClassEqu, FailEqu, Bound, Sol1) ;
            Sol1 = inf % sizes in cluster inconsistent 
        )
    ).
% End added
%
%  Test if the sizes are inconsistent.
%
inconsistent_sizes(Mode, SIZE) :-
    inconsistent_sizes(Mode, SIZE, 1).

:- push_prolog_flag(multi_arity_warnings, off).

inconsistent_sizes([],       [],         0).
inconsistent_sizes([+|Mode], [bot|Size], _) :-
    inconsistent_sizes(Mode, Size, 0).
inconsistent_sizes([+|_],    [S|_],    _) :- S \== bot, !, fail.
inconsistent_sizes([-|Mode], [_|Size], I) :- inconsistent_sizes(Mode,
        Size, I).

:- pop_prolog_flag(multi_arity_warnings).

%
%  Construct the complexity equation for each clause from the input size 
%  and complexity function for the clause.
%
construct_clause_complexity_equs(Pred, ST, Size, Comp, Equ) :-
    find_symbol_field(ST, Pred, (mode), Mode),
    input_sizes(Size, Mode, ISize),
    construct_comp_equs(ISize, Comp, 1, Equ).

%
%  Compose the complexity equation for each mutually exclusive cluster
%  from the complexity equations of its clauses.
%
mutual_exclusive_complexity(_Pred, _ST, ClauseEqu, _, ClauseEqu) :-
    current_pp_flag(prog_lang, java), !.
mutual_exclusive_complexity(Pred, ST, ClauseEqu, FailEqu, ClassEqu) :-
    find_symbol_field(ST, Pred, mutex, Mutex),
    find_symbol_field(ST, Pred, clause, ClauseKeys),
    find_symbol_field(ST, Pred, (mode), Mode),
    ( FailEqu == none -> true ; det_mutex(Pred, DetMutex) ),
    maplist(mutual_exclusive_comp1(ClauseEqu, FailEqu, ClauseKeys, Mode,
            DetMutex),
        Mutex, ClassEqus),
    append(ClassEqus, ClassEqu).

% The cost of a cluster also includes the failure cost of the clauses
% of other clusters that may be entered in its runs ([TOPLAS93],
% p. 856): a clause that is entered and then excluded costs its head
% and the body up to its exclusion point (SEM-1).
mutual_exclusive_comp1(ClauseComp, FailEqu, ClauseKeys, Mode, DetMutex, CList,
        Equs) :-
    ( mutual_exclusive_comp1_(CList, ClauseComp, Equ) ->
        Equs0 = [Equ]
    ;
        mixed_size_cluster_equs(CList, ClauseComp, Equs0)
    ),
    ( FailEqu == none ->
        Equs = Equs0
    ; findall(FEqu-entry(Tested, Indep),
              ( entered_outside_cluster(ClauseKeys, Mode, CList, J),
                ith_list_element(J, FailEqu, FEqu),
                FEqu = equ(_, FSize, _),
                head_input_args(ClauseKeys, Mode, J, Inputs),
                body_tested_positions(FSize, Inputs, 1, Tested),
                ( Tested == [] -> Indep = yes
                ; tested_inputs_independent(ClauseKeys, Mode, DetMutex, J,
                      Tested) -> Indep = yes
                ; Indep = no
                ) ),
              FEqus),
      maplist(add_failure_costs(FEqus), Equs0, Equs)
    ).

add_failure_costs([], Equ, Equ).
add_failure_costs([FEqu-Entry|FEqus], equ(N, ISize, Comp0), Equ) :-
    failure_cost_at_size(FEqu, Entry, ISize, FComp),
    add_expr(Comp0, FComp, Comp1),
    add_failure_costs(FEqus, equ(N, ISize, Comp1), Equ).

% failure_cost_at_size(+FEqu, +Entry, +ISize, -FComp): the failure cost
% of FEqu for inputs of sizes ISize. Entry = entry(Tested, Indep): Tested
% are the input positions whose constant size comes from a body test (L =
% [], N =:= 0) and not from the head, which does not restrict where the
% clause is entered; Indep is yes when the failure cost does not depend
% on the sizes at those positions (tested_inputs_independent/5). A clause
% whose head fixes constant input sizes where ISize has size variables is
% entered only at those sizes, whose equations include it, and one whose
% head fixes a constant size that differs from one of ISize is not
% entered: both add 0. A constant failure cost is added at any sizes.
% Otherwise it fails (and the bound is inf).
failure_cost_at_size(FEqu, entry(Tested0, Indep), ISize, FComp) :-
    FEqu = equ(_, FSize, _),
    differing_positions(Tested0, FSize, ISize, 1, Tested),
    Tested \== Tested0, !,
    failure_cost_at_size(FEqu, entry(Tested, Indep), ISize, FComp).
failure_cost_at_size(equ(N, FSize0, FComp0), entry(Tested, yes), ISize,
        FComp) :-
    Tested \== [], !,
    sizes_at_positions(Tested, FSize0, ISize, 1, FSize),
    failure_cost_at_size(equ(N, FSize, FComp0), entry([], yes), ISize, FComp).
failure_cost_at_size(equ(_, FSize, FComp), entry(Tested, _), ISize, FComp) :-
    Tested == [],
    FSize == ISize, !.
failure_cost_at_size(equ(_, FSize, FComp0), entry(Tested, _), ISize, FComp) :-
    Tested == [],
    size_instance(ISize, FSize), !,
    general_form(FComp0, GComp),
    substitute_sizes(FSize, ISize, GComp, GCompS),
    normal_form(GCompS, FComp).
failure_cost_at_size(equ(_, FSize, _), entry(Tested, _), ISize, Zero) :-
    Tested == [],
    ( size_instance(FSize, ISize) ; different_constant_size(FSize, ISize) ), !,
    normal_form(0, Zero).
failure_cost_at_size(equ(_, _, FComp), entry(Tested, _), _, FComp) :-
    Tested == [],
    general_form(FComp, C),
    number(C).

% The positions of Tested where the size of the clause differs from that
% of the cluster (a void argument, for example, has size 0 in both).
differing_positions(_, [], [], _, []).
differing_positions(Tested, [F|Fs], [I|Is], P, Ps) :-
    P1 is P + 1,
    ( utility_res:member(Tested, P), F \== I -> Ps = [P|Ps1] ; Ps = Ps1 ),
    differing_positions(Tested, Fs, Is, P1, Ps1).

% The input positions with a constant size whose head argument is a
% variable: the size comes from a body test.
body_tested_positions([], [], _, []).
body_tested_positions([S|Ss], [A|As], P, Ps) :-
    P1 is P + 1,
    ( integer(S), var(A) -> Ps = [P|Ps1] ; Ps = Ps1 ),
    body_tested_positions(Ss, As, P1, Ps1).

% FSize with the sizes of ISize at the positions Tested (the failure cost
% does not depend on them).
sizes_at_positions(_, [], [], _, []).
sizes_at_positions(Tested, [F|Fs], [I|Is], P, [S|Ss]) :-
    ( utility_res:member(Tested, P) -> S = I ; S = F ),
    P1 is P + 1,
    sizes_at_positions(Tested, Fs, Is, P1, Ss).

% Extra checks on the consistent input sizes are also performed.
% The form of the input size for all clauses are the same.
mutual_exclusive_comp1_([], _, equ(_, _, Zero)) :-
    normal_form(0, Zero).
mutual_exclusive_comp1_([ClauseNum|CList], ClauseComp, equ(ClauseNum, ISize, Comp)) :-
    ith_list_element(ClauseNum, ClauseComp, CompEqu1),
    CompEqu1 = equ(ClauseNum, ISize, Comp1),
    mutual_exclusive_comp1_(CList, ClauseComp, CompEqu2),
    CompEqu2 = equ(_, ISize, Comp2),
    add_expr(Comp1, Comp2, Comp).

% A cluster whose clauses have different input sizes: the general
% clauses have the input sizes GSize, and each of the others has
% constant input sizes S at some positions where GSize has a size
% variable (e.g., p([]) next to p(X)). A clause with input sizes S only
% applies to inputs of sizes S, so the cluster gives an equation for
% the general clauses and, for each S, an equation for the clauses with
% input sizes S plus the general clauses evaluated at S. It fails (and
% the bound is inf) if no GSize is more general than the other input
% sizes, if an input can be of two of the sizes S, or if a general
% clause evaluated at some S is still recursive.
mixed_size_cluster_equs(CList, ClauseComp, [GEqu|SEqus]) :-
    maplist(clause_equ(ClauseComp), CList, Equs),
    general_input_size(Equs, Equs, GSize),
    split_general_equs(Equs, GSize, GEqus, OEqus),
    sum_equs(GEqus, GEqu),
    group_equs_by_size(OEqus, Groups),
    disjoint_size_groups(Groups),
    maplist(specific_size_equ(GEqus, GSize), Groups, SEqus).

clause_equ(ClauseComp, ClauseNum, Equ) :-
    ith_list_element(ClauseNum, ClauseComp, Equ).

general_input_size([equ(_, GSize0, _)|_], Equs, GSize) :-
    all_size_instances(Equs, GSize0),
    !,
    GSize = GSize0.
general_input_size([_|Equs0], Equs, GSize) :-
    general_input_size(Equs0, Equs, GSize).

all_size_instances([], _).
all_size_instances([equ(_, ISize, _)|Equs], GSize) :-
    size_instance(ISize, GSize),
    all_size_instances(Equs, GSize).

% ISize is GSize or GSize with constants in place of some size variables.
size_instance([], []).
size_instance([S|ISize], [G|GSize]) :-
    ( S == G -> true
    ; integer(S), G = '$'(_, _)
    ),
    size_instance(ISize, GSize).

split_general_equs([], _, [], []).
split_general_equs([E|Equs], GSize, GEqus, OEqus) :-
    E = equ(_, ISize, _),
    ( ISize == GSize ->
        GEqus = [E|GEqus1], OEqus = OEqus1
    ;
        GEqus = GEqus1, OEqus = [E|OEqus1]
    ),
    split_general_equs(Equs, GSize, GEqus1, OEqus1).

sum_equs([equ(N, ISize, Comp)], equ(N, ISize, Comp)) :- !.
sum_equs([equ(N, ISize, Comp1)|Equs], equ(N, ISize, Comp)) :-
    sum_equs(Equs, equ(_, _, Comp2)),
    add_expr(Comp1, Comp2, Comp).

group_equs_by_size([], []).
group_equs_by_size([E|Equs], [ISize-[E|Same]|Groups]) :-
    E = equ(_, ISize, _),
    same_size_equs(Equs, ISize, Same, Others),
    group_equs_by_size(Others, Groups).

same_size_equs([], _, [], []).
same_size_equs([E|Equs], ISize, Same, Others) :-
    E = equ(_, ISize1, _),
    ( ISize1 == ISize ->
        Same = [E|Same1], Others = Others1
    ;
        Same = Same1, Others = [E|Others1]
    ),
    same_size_equs(Equs, ISize, Same1, Others1).

disjoint_size_groups([]).
disjoint_size_groups([S-_|Groups]) :-
    disjoint_from_groups(Groups, S),
    disjoint_size_groups(Groups).

disjoint_from_groups([], _).
disjoint_from_groups([S1-_|Groups], S) :-
    different_constant_size(S, S1),
    disjoint_from_groups(Groups, S).

different_constant_size([S1|_], [S2|_]) :-
    integer(S1), integer(S2), S1 =\= S2, !.
different_constant_size([_|ISize1], [_|ISize2]) :-
    different_constant_size(ISize1, ISize2).

specific_size_equ(GEqus, GSize, ISize-Equs, Equ) :-
    maplist(general_equ_at_size(GSize, ISize), GEqus, GEqusS),
    append(Equs, GEqusS, AllEqus),
    sum_equs(AllEqus, Equ).

general_equ_at_size(GSize, ISize, equ(N, _, Comp), equ(N, ISize, CompS)) :-
    general_form(Comp, GComp),
    substitute_sizes(GSize, ISize, GComp, GCompS),
    normal_form(GCompS, CompS),
    CompS = expr([], _).

substitute_sizes([], [], Comp, Comp).
substitute_sizes([G|GSize], [S|ISize], Comp0, Comp) :-
    ( G == S -> Comp1 = Comp0
    ; substitute(Comp0, G, S, Comp1)
    ),
    substitute_sizes(GSize, ISize, Comp1, Comp).

%
%  Solve the complexity equations corresponding to the mutually exclusive
%  clusters of a predicate.
%
solve_comp_equs(ST, Pred, Equ, FailEqu, Bound, Sol) :-
    classify_equs(Equ, DEqu, BEqu),
%write(DEqu),nl,
%write(BEqu),nl,
    solve_comp_equs1(ST, Pred, DEqu, BEqu, FailEqu, Bound, NSol),
    general_form(NSol, Sol).

solve_comp_equs1(ST, Pred, DE, BE, FailEqu, Bound, Sol) :-
    abnormal_equs(BE, S),
%write(S),nl,
    (
        general_form(S, 0) ->
        solve_comp_equs2(DE, BE, FailEqu, Bound, ST, Pred, Sol)
    ;
        bound_bottom(Bound, Sol0),
        normal_form(Sol0, Sol)
    ).
% Commented out by PLG
% Sol = inf).

solve_comp_equs2(DE, [], FailEqu, Bound, ST, Pred, Sol) :-
    DE \== [],
    !,
    (
        indirect_recursion(DE, Pred) ->
        solve_comp_non_diff_equs(Bound, DE, Sol)
    ;
        solve_comp_diff_equs(DE, [], FailEqu, Bound, ST, Pred, Sol)
    ).
solve_comp_equs2([], BE, _FailEqu, Bound, _ST, _Pred, Sol) :-
    BE \== [],
    !,
    solve_comp_non_diff_equs(Bound, BE, Sol).
solve_comp_equs2(DE, BE, FailEqu, Bound, ST, Pred, Sol) :-
    DE \== [],
    BE \== [],
    (
        indirect_recursion(DE, Pred) ->
        (
            solve_comp_non_diff_equs(Bound, DE, S1),
            solve_comp_non_diff_equs(Bound, BE, S2),
% Commented out by PLG (25-Mar-97) 
% max_expr(S1,S2,Sol)
% Added by PLG (25-Mar-97)
            up_low_approximation_expr(Bound, S1, S2, Sol)
        )
    ;
        solve_comp_diff_equs(DE, BE, FailEqu, Bound, ST, Pred, Sol)
    ).

%
solve_comp_diff_equs(DE, BE, FailEqu, Bound, ST, Pred, Sol) :-
    exprs_one_index_reducible(DE, Pred, 1, IS, RDE, Pos),
    (
        BE == [] ->
        implicit_boundary_condition(Bound, ST, Pred, Pos, FailEqu, RBE)
    ; % implicit failure
        boundary_condition_one_index_reducible(BE, IS, Pos, RBE)
    ),
%write(RBE),nl,
% Added by PLG 
    replace_values_in_equs(RDE, RBE, Pred, NewRDE),
    solve_one_index_comp_diff_equs(NewRDE, RBE, Bound, ST, Pred, Pos, Sol),
    !.
% End added.
% Commented out by PLG:
% solve_one_index_comp_diff_equs(RDE,RBE,ST,Pred,Pos,Sol),!.
solve_comp_diff_equs(DE, BE, _FailEqu, Bound, _, Pred, Sol) :-
    exprs_two_indices_reducible(DE, Pred, 1, IS, Pos),
    adjust_pos(Pos, NPos),
    reduce_two_indices_exprs(DE, Pred, 1, IS, NPos, NDE),
    NPos = [Pos1, Pos2],
    POS1 is Pos1 -2,
    POS2 is Pos2 -2,
    boundary_condition_two_indices_reducible(BE, IS, [POS1, POS2], NBE
    ),
    solve_two_indices_diff_equs(NDE, NBE, Pred, Bound, Sol),
    !.
solve_comp_diff_equs([equ(_,Vars,expr([term([Recursion],U)],H))],
                     [equ(_,BTerms,G)], _FailEqu, _Bound, _, Pred, Sol) :-
    solve_general_linear_case(Vars, Recursion, U, H, BTerms, G, Pred, _I, Sol).
% Commented out PLG
% solve_comp_diff_equs(_,_,_,_,inf).
% Added by PLG. Modified by EMM
solve_comp_diff_equs(_, _, _, Bound, _, _, Sol) :-
    bound_bottom(Bound, Sol0),
    normal_form(Sol0, Sol).
%End added.

%
%
% Commented out by PLG (25-Mar-97)
%% solve_one_index_comp_diff_equs([],_,_,_,_,Zero) :- normal_form(0,Zero).
%% solve_one_index_comp_diff_equs([equ(_,Var,OC)|DE],BE,ST,Pred,Pos,Sol) :-
%%      %diff_equ_type(OC,Var,Pred,An1,An2,Bn,Type),
%%      %general_form(OC,R),
%%      %write(R),nl,
%%      %write(Var),nl,
%%      (indirect_recursion_expr(OC,Pred) ->
%%              Sol1 = OC;
%%              solve_typed_diff_equ(comp,OC,BE,Var,ST,Pred,Pos,Sol1)),
%%      %solve_one_index_comp_diff_equ(Type,BE,Var,An1,An2,Bn,ST,Pred,Pos,Sol1),
%%      %general_form(Sol1,GSol),
%%      %write(GSol),nl,
%%      solve_one_index_comp_diff_equs(DE,BE,ST,Pred,Pos,Sol2),
%%      max_expr(Sol1,Sol2,Sol).
% Added by PLG (25-Mar-97)

solve_one_index_comp_diff_equs([DEqu], BE, Bound, ST, Pred, Pos, Sol) :- !,
    solve_one_index_one_comp_diff_equation(DEqu, BE, Bound, ST, Pred, Pos,
        Sol).
solve_one_index_comp_diff_equs([DEqu|DE], BE, Bound, ST, Pred, Pos, Sol) :-
    solve_one_index_one_comp_diff_equation(DEqu, BE, Bound, ST, Pred, Pos,
        Sol1),
    solve_one_index_comp_diff_equs(DE, BE, Bound, ST, Pred, Pos, Sol2),
    up_low_approximation_expr(Bound, Sol1, Sol2, Sol).

solve_one_index_one_comp_diff_equation(equ(_, Var, OC), BE, Bound, ST, Pred,
        Pos, Sol1) :-
    ( indirect_recursion_expr(OC, Pred) ->
        Sol1 = OC
    ;
        solve_typed_diff_equ_comp(OC, BE, Var, Bound, ST, Pred, Pos, Sol1)
    ).

% PLG
% solve_typed_diff_equ_comp(+DE,+BE,+Var,+Bound,+ST,+Pred,+Pos,-Sol):
% Solve a difference equation DE with boundary equations BE.
% +DE: a normal form expression.
% +BE: a list of equation. An equation is of type equ(N, ISize, Expre),
% where N is a natural number that indicates the clause to which the 
% equation refers to, ISize is the input size (it can be a natural
% number or a variable, and Expre is a normal form expression.
% Var is the (input) variable to which the difference equation depends on.
% It corresponds to the argument number Pos.
% ST symbol table.
% Pred: predicate/arity to which the equation refers to.

solve_typed_diff_equ_comp(DE, BE, Var, Bound, ST, Pred, Pos, Sol) :-
% Added by PLG (14-May-97)
% for debugging PLG
% debug
% write('Comp diff. equ:'),
% general_form(DE, GDE), nl, write(GDE), nl,
% write('Comp bound. equ:'),
% write_equs_general_form(BE),
% write('Reducible to Var: '), write(Var), nl,         
% End added
    ( product_diff_equ(DE, Pred, NDE) ->
        diff_equ_type(NDE, Var, Pred, A1n, A2n, Bn, Dtype),
        log_base_equs(BE, NBE),
        solve_one_index_comp_diff_equ(Dtype, NBE, Var, A1n, A2n, Bn,
            Bound, ST, Pred, Pos, Sol1),
        exp_solution(Sol1, Sol)
% Added by PLG (14-May-97)
% debug
% write('Comp diff. Prod. solution:'),
% general_form(Sol, GSol), nl, write(GSol), nl
% End added
    ;
        diff_equ_type(DE, Var, Pred, A1n, A2n, Bn, Dtype),
        solve_one_index_comp_diff_equ(Dtype, BE, Var, A1n, A2n, Bn,
            Bound, ST, Pred, Pos, Sol)
% Added by PLG (14-May-97)
% debug
% write('Comp diff. solution:'),
% general_form(Sol, GSol), nl, write(GSol), nl
% End added
    ).


% End added

solve_one_index_comp_diff_equ(second_order, BE, Var, An1, An2, Bn, Bound, _, _,
        _, Sol) :-
    !,
    boundary_conds(BE, Ival),
    solve_diff_equ(second_order, Bound, Var, An1, An2, Bn, Ival, Sol).
solve_one_index_comp_diff_equ(Type, BE, Var, An1, An2, Bn, Bound, ST, Pred,
        Pos, Sol) :-
    solve_one_index_comp_diff_equ1(BE, Type, Var, An1, An2, Bn, Bound, ST,
        Pred, Pos, Sol).

% Commented out by PLG (25-Mar-97)
%% solve_one_index_comp_diff_equ1([],_,_,_,_,_,_,_,_,Zero) :- normal_form(0,Zero).
%% solve_one_index_comp_diff_equ1([E|BE],Type,Var,An1,An2,Bn,ST,Pred,Pos,Sol) :-
%%      E = equ(_,Index,Val),
%%      (integer(Index) ->
%%              (boundary_conds([E],Ival),
%%               %write(Ival),nl,
%%               solve_diff_equ(Type,Var,An1,An2,Bn,Ival,Sol1));
%%              (comp_boundary_cond(E,ST,Pred,Pos,Ival),
%%               %write(Ival),nl,
%%               solve_diff_equ(Type,Var,An1,An2,Bn,Ival,TS),
%%               %write(TS),nl,
%%               max_expr(TS,Val,Sol1))),
%%      %general_form(Sol1,GSol),
%%      %write(GSol),nl,
%%      solve_one_index_comp_diff_equ1(BE,Type,Var,An1,An2,Bn,ST,Pred,Pos,Sol2),
%%      max_expr(Sol1,Sol2,Sol).

% Added by PLG (25-Mar-97)

solve_one_index_comp_diff_equ1([E], Type, Var, An1, An2, Bn, Bound, ST,
        Pred, Pos, Sol) :- !,
    solve_one_index_one_comp_diff_equation1(E, Type, Var, An1, An2, Bn,
        Bound, ST, Pred, Pos, Sol).
solve_one_index_comp_diff_equ1([E|BE], Type, Var, An1, An2, Bn, Bound, ST,
        Pred, Pos, Sol) :-
    solve_one_index_one_comp_diff_equation1(E, Type, Var, An1, An2, Bn,
        Bound, ST, Pred, Pos, Sol1),
    solve_one_index_comp_diff_equ1(BE, Type, Var, An1, An2, Bn, Bound, ST,
        Pred, Pos, Sol2),
    up_low_approximation_expr(Bound, Sol1, Sol2, Sol).

solve_one_index_one_comp_diff_equation1(E, Type, Var, An1, An2, Bn, Bound, ST,
        Pred, Pos, Sol1) :-
    E = equ(_, Index, Val),
    ( integer(Index) ->
        boundary_conds([E], Ival),
        solve_diff_equ(Type, Bound, Var, An1, An2, Bn, Ival, Sol1)
    ;
        comp_boundary_cond(E, Bound, ST, Pred, Pos, Ival),
        solve_diff_equ(Type, Bound, Var, An1, An2, Bn, Ival, TS),
        up_low_approximation_expr(Bound, TS, Val, Sol1)
    ).


%
%  Compute the boundary condition for a complexity difference equation.
%
comp_boundary_cond(equ(Num, Var, Val), Bound, ST, Pred, Pos, [val(Iind,
                Ival)]) :-
    min_unifiable_term_sizes(Bound, ST, Pred, Num, Pos, MinSize),
    ( integer(MinSize) ->
        normal_form(MinSize, Iind),
        general_form(Val, Nval),
        substitute(Nval, Var, MinSize, Sval),
        normal_form(Sval, Ival)
    ;
        Iind = bot,
        Ival = bot
    ).

min_unifiable_term_sizes(Bound, ST, Pred, Num, Pos, MinSize) :-
    find_symbol_field(ST, Pred, mutex, Mutex),
    mutex_cluster(Mutex, Num, Cluster),
    ( min_unifiable_term_sizes1(Cluster, Bound, ST, Pred, Pos, _, MS) ->
        MinSize = MS
    ; MinSize = bot
    ).

mutex_cluster([],        _,   []).
mutex_cluster([M|Mutex], Num, Cluster) :-
    ( utility_res:member(M, Num) ->
        Cluster = M;
        mutex_cluster(Mutex, Num, Cluster) ).

min_unifiable_term_sizes1([], _, _, _, _, MinSize, MinSize) :- integer(
        MinSize).
min_unifiable_term_sizes1([Num|Cluster], Bound, ST, Pred, Pos, MinSize,
        FMinSize) :-
    min_unifiable_term_size(Bound, ST, Pred, Num, Pos, MinSize1),
    ( var(MinSize) ->
        integer(MinSize1),
        min_unifiable_term_sizes1(Cluster, Bound, ST, Pred, Pos,
            MinSize1, FMinSize)
    ;
        integer(MinSize1),
        MinSize =:= MinSize1,
        min_unifiable_term_sizes1(Cluster, Bound, ST, Pred, Pos,
            MinSize1, FMinSize)
    ).

implicit_boundary_condition(Bound, ST, Pred, Pos, FailEqu,
        [equ(_, Size, Val)]) :-
    find_symbol_field(ST, Pred, measure, Measure),
    find_symbol_field(ST, Pred, (mode),  Mode),
    real_pos(Mode, Pos, 1, RealPos),
    ith_list_element(RealPos, Measure, M),
    find_symbol_field(ST, Pred, clause, ClauseKeys),
    min_unifiable_implicit_term_size(ClauseKeys, Bound, M, RealPos,
        MinSize),
%write(MinSize),nl,
    Size is MinSize -1,
    implicit_boundary_cost(M, Pred, ClauseKeys, RealPos, Pos, Size, FailEqu,
        Val).

% No clause gets past its tests at the implicit boundary, but under the
% int measure MinSize comes from the tests of the clauses, so the
% clauses whose head argument may be of size Size are entered there and
% cost their failure costs (SEM-1). Under the other measures MinSize
% comes from the heads, and no clause is entered at Size. Sizes are
% naturals (SEM-4): there is no input of size -1.
implicit_boundary_cost(int, Pred, ClauseKeys, RealPos, Pos, Size, FailEqu,
        Val) :-
    FailEqu \== none, Size >= 0, !,
    findall(F,
            ( nth_clause_key(ClauseKeys, 1, J, ClauseKey),
              clause_key(ClauseKey, ClausePPKey, _),
              clause_head(ClausePPKey, Head),
              arg(RealPos, Head, Arg),
              ( var(Arg) -> true ; integer(Arg), Arg =:= Size ),
              ith_list_element(J, FailEqu, equ(_, FSize, FComp)),
              failure_cost_at_index(Pred, FSize, Pos, Size, FComp, F) ),
            Fs),
    sum_failure_costs(Fs, Val).
implicit_boundary_cost(_, _, _, _, _, _, _, Zero) :-
    normal_form(0, Zero).

nth_clause_key(ClauseKeys, _, _, _) :- var(ClauseKeys), !, fail.
nth_clause_key([C|_], J, J, C).
nth_clause_key([_|Cs], J0, J, C) :- J1 is J0 + 1, nth_clause_key(Cs, J1, J, C).

% The failure cost FComp (input sizes FSize) at Size for the input
% position Pos; inf if it still depends on the predicate itself.
failure_cost_at_index(Pred, FSize, Pos, Size, FComp, F) :-
    ith_list_element(Pos, FSize, V),
    general_form(FComp, GComp),
    ( V = '$'(_, _) -> substitute(GComp, V, Size, GComp1) ; GComp1 = GComp ),
    ( mentions_pred(GComp1, Pred) -> normal_form(inf, F)
    ; normal_form(GComp1, F) ).

% The cost expression E refers to the cost of Pred (F(A, _, Sizes)).
mentions_pred(E, F/A) :-
    nonvar(E), functor(E, _, N0), N0 > 0,
    ( functor(E, F, 3), arg(1, E, A1), A1 == A -> true
    ; functor(E, _, N), between(1, N, I), arg(I, E, X), mentions_pred(X, F/A)
    ), !.

sum_failure_costs([], Zero) :- normal_form(0, Zero).
sum_failure_costs([F|Fs], Val) :-
    sum_failure_costs(Fs, Val0),
    add_expr(F, Val0, Val).

min_unifiable_implicit_term_size(ClauseKeys, _Bound, _, _, inf) :-
    var(ClauseKeys),
    !.
min_unifiable_implicit_term_size([ClauseKey|Cs], Bound, M, Pos, MinSize) :-
    clause_key(ClauseKey, ClausePPKey, _Key),
    min_unifiable_term_size1(M, Bound, ClausePPKey, Pos, MS1),
    min_unifiable_implicit_term_size(Cs, Bound, M, Pos, MS2),
% Warning: check this!
    minimum(MS1, MS2, MinSize).
