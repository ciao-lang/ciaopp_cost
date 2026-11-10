:- module(resources,
        [complexity_analysis/5],
        [assertions,datafacts,
% regtypes, (already in inferres_decl)
            resources(inferres_decl),
            library(resdefs/resources_decl), datafacts]).

% ciao library:
:- use_module(engine(messages_basic), [messages/1, message/2]).
:- use_module(library(messages),
        [
            error_message/1,
            error_message/2,
            note_message/2,
            warning_message/2
        ]).
:- use_module(ciaopp(ciaopp_log), [pplog/2]).
:- use_module(ciaopp(analysis_stats), [pp_statistics/2, stat_no_store/2]).
:- use_module(library(hiordlib), [maplist/3]).
:- use_module(library(lists), [member/2]).
:- use_module(library(llists), [flatten/2]).
% ciaopp library:
:- use_module(ciaopp(preprocess_flags),
        [set_pp_flag/2, current_pp_flag/2]).
:- use_module(ciaopp(infer/infer_db),                      [inferred/3, domain/1]).
:- use_module(ciaopp(infer/infer_dom),                     [knows_of/2]).
:- use_module(ciaopp(infer/vartypes),                      [get_vartype/4]).
:- use_module(library(compiler/p_unit/program_keys), [get_predkey/3]). % predkey_from_sg/2
:- use_module(domain(nfdet/nfsets), [closed_var_list/2]).
:- use_module(typeslib(typeslib), [set_top_type/1]).
% own library:
:- use_module(resources(dependency_res/dependency__res),
        [dependency_analysis/7]).
:- use_module(resources(determinacy_res/determinacy__res),
        [determinacy_analysis/5]).
:- use_module(resources(init_res/gran_init_res),
        [cls_init_gran_system/10]).
:- use_module(resources(gran_res/size_rel_res),
        [input_arg_size_relation/7]).
:- use_module(resources(size_res/size__res),         [size_analysis/9]).
:- use_module(resources(time_res),                   [time_analysis/10]).
:- use_module(resources(top_res/error_res),          [error_message/3]).
:- use_module(resources(solution_res/relation_res),  [relation_analysis/10]).
:- use_module(resources(solution_res/solution__res), [solution_analysis/11]).
:- use_module(resources(algebraic_res/compare_res),  [order_of_function/2]).
:- use_module(resources(res_assrt_defs/resources_lib),
        [current_resources_by_approx/2,
            load_resources_modules/0,
            cleanup_resources_db/0,
            get_gran_resources/1,
            get_program_info/8,
            set_program_info/8,
            get_dependency_info/6,
            set_dependency_info/6
        ]).
:- use_module(resources(init_res/symtable_res)).
:- use_module(resources(dependency_res/position_res), [new_pos/3]).

% ?- error_in_lns(_, _, note, ['Loading resources analysis']).

% for tracing
% :- use_module(resources(dependency_res/trace_ldg), [trace_ldg/1]).
% :- use_module(resources(dependency_res/trace_adg), [trace_adg/1]).
% :- use_module(ciaopp(infer)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
:- multifile issue_debug_messages/1.
:- data issue_debug_messages/1.
%% Only for debugging purposes, uncomment these lines.
%issue_debug_messages(time_res).
%issue_debug_messages(size__res).
%issue_debug_messages(diff_equ_res).
%issue_debug_messages(resources).
%issue_debug_messages(init_res).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%--------------------------------------------------------------------------
:- doc(author, "Pedro L@'{o}pez").
:- doc(author, "Edison Mera (recent updates)").
:- doc(author, "Jorge Navas").
:- doc(author, "V@'{i}ctor P@'{e}rez").
:- doc(author, "Jose F. Morales (maintenance and integration into the Ciao system)").
:- doc(author, "Louis Rustenholz (documentation)").
:- doc(author, "Manuel Hermenegildo").

:- doc(bug, "1. Generalize builtins and meta-calls.").
:- doc(bug, "2. Add exact cost analyses.").
:- doc(bug, "3. Use trusts.").


:- doc(module, "This component implements the cost analysis. It is an
   evolution of CASLOG, the cost analyzer of Debray and Lin (ACM TOPLAS,
   1993), which was integrated into CiaoPP and has since been extended and
   improved in several ways, such as lower bounds and user-defined
   resources.").

% TODO: To recover an up-to-date image relating resources' components for the
% documentation, fix and use ciaopp/doc/figs/README.pl
:- doc(appendix, "The (basic) organization of the
code is as follows (the picture does not show all modules for simplicity):

 (Missing image commented out)
 @comment{@image{resources}}

Module @lib{resources} is in charge of interfacing with the rest of CiaoPP.
Modules @lib{dependency}, @lib{determinacy}, @lib{size_rel}, @lib{size},
@lib{solution}, and @lib{time} implement different analyses which are
instrumental in inferring cost information. The analysis uses mode and measure
information collected previously. It also uses non-failure information
from @lib{infer}. Cost information inferred is stored in @lib{infer_db}.
").

:- push_prolog_flag(multi_arity_warnings, off).

:- use_module(ciaopp(infer/infer_db),     [cleanup_infer_db/1]).
:- use_module(ciaopp(infer/vartypes),     [gather_vartypes/2]).
:- use_module(ciaopp(infer/gather_modes), [gather_modes/4]).
:- use_module(resources(resources_basic)).
:- use_module(resources(resources_register)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Hook to dynamic loading of analysis:
:- multifile loaded_analysis/1.
loaded_analysis(Analysis) :- provided_analysis(Analysis).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- multifile analysis/4.

analysis(resources, Cls, Ds, Info) :-
    !,
    stat_no_store(analysis_resources(Cls,Ds,Info), TotalT),
    pplog(analyze_module, ['{analyzed by resources in ', time(TotalT), ' msec.}']).

analysis_resources(Cls, Ds, Info) :-
    stat_no_store(analysis_resources_init(Cls,Ds,NewCls,NewDs), InitT),
    pplog(analyze_module, ['{init for resources in ', time(InitT), ' msec.}']),
    (
        current_resources_by_approx(Approx, Resources),
        verify_nf_if_req(Approx),
        complexity_analysis(resources, Resources, Approx, NewCls, NewDs),
        fail
    ;
        retract_fact(time(prep,TPre)),
        retract_fact(time(ana,TAna)),
        Total is TPre + TAna,
        TimeInfo = time(Total,[(prep,TPre),(ana,TAna)]),
        Info = [TimeInfo]
    ).

verify_nf_if_req(ub).
verify_nf_if_req(lb) :-
    ( knows_of(not_fails, NFAn), domain(NFAn) -> true
%%      ; warning_message(
%%              "Non-failure information not available. "||
%%              "Skipping lower bound resource analysis.")
    ; note_message(
            "Non-failure information not available. "||
            "Skipping lower bound resource analysis.",
            [])
    ).

analysis_resources_init(Cls, Ds, NewCls, NewDs) :-
    retractall_fact(time(_,_)),
    cleanup_infer_db(resources),
    cleanup_infer_db(modes),
    cleanup_infer_db(vartypes),
    cleanup_resources_db,
    gather_vartypes(Cls, _Trusts),
    gather_modes(Cls, Ds, NewCls, NewDs),
    load_resources_modules.

:- pop_prolog_flag(multi_arity_warnings).

:- pred complexity_analysis(+Analysis, +Resources, +Approx, +Clauses, +Dicts) +
    not_fails.

complexity_analysis(Analysis, Resources, Approx, Clauses, Dicts) :-
    % (para_grain is defined only with ciaopp_extra; none by default)
    ( current_pp_flag(para_grain, Gr0) -> Gr = Gr0 ; Gr = none ),
    ( Gr == none ->
        complexity_analysis_(Analysis, Resources, Approx, Gr, Clauses,
            Dicts)
    ; ( Gr == gr_res ->
            get_gran_resources(Gran_Res_s),
            ( Gran_Res_s = [none] ->
                warning_message(
                    "No resources selected for granularity analysis [~q]",
                    [Approx])
            ;
                set_pp_flag(para_grain_res, Gran_Res_s),
                complexity_analysis_(Analysis, Resources, Approx, Gr,
                    Clauses, Dicts)
            )
        ;
            warning_message("The granularity option ~q is not valid", [Gr])
        )
    ),
    !.

is_time_analysis(resources). % EMM

is_size_analysis(size). % EMM

%--------------------------------------------------------------------------

:- check comp complexity_analysis_/6 + not_fails.

complexity_analysis_(Analysis, Resources, Approx, Gr, Clauses, Dicts) :-
    is_time_analysis(Analysis),
    !,
    time_complexity_analysis(Analysis, Resources, Approx, Gr, Clauses,
        Dicts).
complexity_analysis_(Analysis, Resources, Approx, _Gr, Clauses, Dicts) :-
    is_size_analysis(Analysis),
    term_size_analysis(Analysis, Resources, Approx, Clauses, Dicts).

%--------------------------------------------------------------------------

safe_get_vartype(Key, Goal, Call_VarType, Succ_VarType) :-
    get_vartype(Key, Goal, Call_VarType, Succ_VarType),
    !.
safe_get_vartype(_Key, Goal, Types, Types) :-
    create_worst_case_types(Goal, Types).

create_worst_case_types(Goal, Types) :-
    closed_var_list(Goal, Varlist),
    maplist(assign_term_type_to_variable, Varlist, Types).

assign_term_type_to_variable(Var, Prop) :-
    ( current_pp_flag(prog_lang, ciao) ->
        set_top_type(F),
        Prop =.. [F, Var]
    ;
        Prop = Var/top
    ).

%--------------------------------------------------------------------------

:- pred program_info(+Clauses, +Dicts, -BT, -ST, -SCCG, -GT, -GCG, -Directs,
                  -DirDicts, -Error)
   + det.

program_info(_Clauses, _Dicts, BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error) :-
    get_program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error), !.
program_info(Clauses, Dicts, BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error) :-
    cls_init_gran_system(Clauses, Dicts, BT, ST, SCCG, GT, GCG,
                         Directs, DirDicts, Error),
    set_program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error).

:- pred dependency_info(+Comp, +BT, ?ST, -Adg, -Ldg, -Gvars, -Error)
   + det.

% We need to store ST info too because variables are renamed for
% different bounds.
dependency_info(Comp, _BT, ST, Adg, Ldg, Gvars, Error) :-
    get_dependency_info(Comp, ST, Adg, Ldg, Gvars, Error), !.
dependency_info(Comp, BT, ST, Adg, Ldg, Gvars, Error) :-
    dependency_analysis(Comp, BT, ST, Adg, Ldg, Gvars, Error),
    set_dependency_info(Comp, ST, Adg, Ldg, Gvars, Error).

:- comp time_complexity_analysis/6 + not_fails. % rtcheck -- EMM

:- doc(time_complexity_analysis/6, "Performs the cost analysis of
    the program given as a list, in the fashion determined by the
    @var{Approx} variable. The clause list is in standard
    format but should include @tt{mode} and @tt{measure}
    directives.").
time_complexity_analysis(Analysis, Resources, Approx, Gr, Clauses, Dicts) :-
% ciao:inverse_rewrite_source_program0(Clauses, NClauses),
    approx_to_bound(Approx, Bound),
%       init_trusted_costs(Approx, Resources, ST),
%       init_external_preds(Clauses, Approx, Resources, ST),
    stat_acc(program_info(Clauses,Dicts,BT,ST,SCCG,GT,GCG,Directs,DirDicts,Error), prep, TPre),
%       analysis_check(SCCG, ST, Error2),
%       Error is Error1 * Error2,
    ( Error =:= 1 ->
        pplog(analyze_module,
              ['{preprocessed for ', Approx, ' bounds cost analysis in ', time(TPre), ' msec.}']),
        stat_acc(cs_analysis(SCCG,Resources,Approx,Bound,Gr,BT,ST,GT,1,Error3), ana, TAna),
        ( Error3 =:= 1 ->
            ( current_pp_flag(prog_lang, ciao) ->
                pplog(analyze_module,
                      ['{', Approx, ' bounds cost analysis performed in ', time(TAna), ' msec.}'])
            ;
                output_java_statistics(Approx)
            ),
            !,
            asserta_fact(inferred(Analysis, '$current_punit',
                    comp_info(ST, SCCG, GT, GCG, Directs, DirDicts))),
            output_complexity_analysis(Analysis, Approx, Resources, ST)
        ;
            error_message(nocost, _, _)
        )
    ;
        error_message(nocost, _, _)
    ),
    maplist(bottom_entry_to_note, BT, Notes0),
    flatten(Notes0, Notes),
    messages(Notes),
    !.

% TODO: Notes must be turned off by default, perhaps must be shown
% only if verbose mode is activated -- EMM

bottom_entry_to_note(bt(PredName, Approx, Type, BTE), [Message|Messages]) :-
    (
        current_pp_flag(verbosity, Verb),
        member(Verb, [off, low]) ->
        Message = []
    ;
        Message =
        note([Approx, ' of predicate ', ~~(PredName), ' requires ',
                TypeName, ' information. Assertion recommended.' ])
    ),
    functor(Type, TypeName, _),
    maplist(bottom_element_to_message, BTE, Messages),
    !.
bottom_entry_to_note(bp(Platform),
        [note(['Using ', Platform, ' as default platform'])]).

message_type(default, note).
message_type(top,     note). % TODO:[new-resources] was 'warning' in master

bottom_element_to_message(bs(C, L, N),
        message(warning, ['Undefined size for clause ', ~~(C),
                ', literal ', ~~(L), ', argument ', N])).
bottom_element_to_message(bm(C, L, N),
        message(warning, ['Undefined measure for clause ', ~~(C),
                ', literal ', ~~(L), ', argument ', N, ' (using size)'])).
bottom_element_to_message(be(Name, PreType, Value), Message) :-
    message_type(PreType, MessageType),
    (
        MessageType = note,
        current_pp_flag(verbosity, Verb),
        member(Verb, [off, low]) ->
        Message = []
    ;
        Message = message(MessageType, ['Taking ', PreType,
                ' value for ', Name, ': ', Value])
    ).

% A component that cannot be analyzed (cs_analysis_each/9 returns
% Error = 0) gets trivial bounds (top_analysis/5), and the analysis
% goes on with the other components.
cs_analysis(_,  _, _, _, _, _, _, _, 0,     0) :- !.
cs_analysis([], _, _, _, _, _, _, _, Error, Error).
cs_analysis([Comp|SCCG], Resources, Approx, Bound, Gr, BT, ST, GT, 1,
        Error1) :-
    cs_analysis_each(Comp, Resources, Approx, Bound, Gr, BT, ST, GT,
        Error),
    ( Error =:= 1 ->
        true
    ; top_analysis(Comp, Resources, Approx, Bound, ST)
    ),
    cs_analysis(SCCG, Resources, Approx, Bound, Gr, BT, ST, GT, 1,
        Error1).

% Give the predicates of a component that cannot be analyzed the
% trivial sizes, number of solutions and costs for Bound (inf for upper
% bounds, 0 for lower bounds), so that the components that depend on it
% can be analyzed. Information that is already in the symbol table is
% kept.
top_analysis([], _, _, _, _).
top_analysis([Pred|Comp], Resources, Approx, Bound, ST) :-
    warning_message("~w bounds cost analysis not possible for ~q: "||
        "assuming trivial bounds for it", [Approx, Pred]),
    bound_bottom(Bound, Top),
    find_symbol_field(ST, Pred, (mode), Mode),
    top_size(Mode, 1, Top, Size),
    top_symbol_field(ST, Pred, size, Size),
    top_symbol_field(ST, Pred, relation, inf),
    top_symbol_field(ST, Pred, det, [Top]),
    find_symbol_field(ST, Pred, resources(Resources), [Costs]),
    top_costs(Costs, Top),
    top_analysis(Comp, Resources, Approx, Bound, ST).

top_symbol_field(ST, Pred, Type, Value) :-
    find_symbol_field(ST, Pred, Type, Value0),
    ( var(Value0) ->
        insert_symbol_field(ST, Pred, Type, Value)
    ; true
    ).

% The size of an input argument is the size of its position.
top_size([], _, _, []).
top_size([(+)|Mode], N, Top, [Pos|Size]) :- !,
    new_pos(0, N, Pos),
    N1 is N+1,
    top_size(Mode, N1, Top, Size).
top_size([_|Mode], N, Top, [Top|Size]) :-
    N1 is N+1,
    top_size(Mode, N1, Top, Size).

top_costs([], _).
top_costs([Cost|Costs], Top) :-
    ( var(Cost) -> Cost = Top ; true ),
    top_costs(Costs, Top).

:- pred cs_analysis_each/9
   :: list(predname) * list(resource_id) * approx * bound * term *
   list(bottom_entry) * list(symbol_entry) * list * nnegint
   + ( not_fails, is_det ).
cs_analysis_each(Comp, Resources, Approx, Bound, Gr, BT, ST, GT, Error) :-
    record_java_time(size, start),
    dependency_info(Comp, BT, ST, Adg, Ldg, Gvars, Error),
%       trace_adg(Adg),
%       trace_ldg(Ldg),
    (
        Error =:= 1 ->
        size_analysis(Comp, Approx, Bound, BT, ST, Comp, Adg, Gvars, Size),
        record_java_time(size, end),
% Size relations for granularity control transformation.
        ( Gr == gr_res ->
            input_arg_size_relation(Comp, Bound, BT, ST, Adg, Gvars, GT)
        ;
            true
        ),
        relation_analysis(Comp, Approx, BT, ST, Comp, Size, Adg, Gvars,
            Ldg, _),
        determinacy_analysis(Comp, Approx, BT, ST, Adg),
        solution_analysis(Comp, Approx, Bound, BT, ST, Comp, Size, Adg,
            Gvars, Ldg, _),
        record_java_time(resources, start),
        time_analysis(Comp, Resources, Approx, BT, ST, Size, Adg, Gvars,
            Ldg, _),
        record_java_time(resources, end)
    ;
        true
    ).

output_complexity_analysis(_Analysis, _Approx, _Resources, ST) :-
    var(ST),
    !.
output_complexity_analysis(Analysis, Approx, Resources, ST) :-
    nonvar(ST),
    ST = [Entry|Rest],
    Entry = st(Pred, _ClauseList, Mode, Measure, Mutex, Solution_Det,
        Size, Relation, ResourceList, Domain),
    output_complexity_trust_info(Analysis, Approx, Resources, Pred, Mode,
        Measure, Mutex, Solution_Det, Size, Relation, ResourceList,
        Domain),
    output_complexity_analysis(Analysis, Approx, Resources, Rest).

output_complexity_trust_info(Analysis, Approx, Resources, Pred, Mode, Measure,
        Mutex, Solution_Det, Size, Relation, ResourceList, Domain) :-
    Pred = F/A,
    functor(Goal, F, A),
    get_predkey(F, A, Key),
    safe_get_vartype(Key, Goal, Call_VarType, Succ_VarType),
    current_symbol_resources(Resources, Cost, ResourceList),
    (
        Approx == o ->
        maplist((''(V1,V2) :- maplist(order_of_function,V1,V2)), Cost, Out_Cost),
        maplist(order_of_function, Size, Out_Size)
    ;
        Cost = Out_Cost,
        Size = Out_Size
    ),
    asserta_fact(inferred(Analysis, Goal,
            complexity(Call_VarType, Succ_VarType, Mode, Measure, Mutex,
                Solution_Det, Out_Size, Relation, Approx, Resources,
                Out_Cost, Domain))).

% 
%-----------------------------------------------------------------------------

term_size_analysis(Size_Analysis, Resources, Approx, Clauses, Dicts) :-
    approx_to_bound(Approx, Bound),
    stat_acc(program_info(Clauses,Dicts,BT,ST,SCCG,GT,_,_,_,Error), prep, TPre),
%       analysis_check(SCCG, ST, Error2),
%       Error is Error1 * Error2,
    (
        Error =:= 1 ->
        (
            pplog(analyze_module,
                  ['{preprocessed for ', Approx, ' bounds size analysis in ', time(TPre), ' msec.}']),
            stat_acc(tsize_analysis(SCCG,Approx,Bound,BT,ST,GT,Error3), ana, TAna),
            (
                Error3 =:= 1 ->
                pplog(analyze_module,
                      ['{', Approx, ' bounds size analysis performed in ', time(TAna), ' msec.}']),
                !,
                output_term_size_analysis(Size_Analysis, Approx,
                    Resources, ST)
            ;
                error_message(nosize, _, _)
            )
        )
    ;
        error_message(nosize, _, _)
    ).

tsize_analysis([],          _,      _,     _,  _,  _,  1).
tsize_analysis([Comp|SCCG], Approx, Bound, BT, ST, GT, Error1) :-
    dependency_info(Comp, BT, ST, Adg, _Ldg, Gvars, Error),
    (
        Error =:= 1 ->
        size_analysis(Comp, Approx, Bound, BT, ST, Comp, Adg, Gvars,
            _Size),
        tsize_analysis(SCCG, Approx, Bound, BT, ST, GT, Error1)
    ;
        Error1 = 0
    ).

output_term_size_analysis(_Size_Analysis, _Approx, _Resources, ST) :-
    var(ST),
    !.
output_term_size_analysis(Size_Analysis, Approx, Resources, ST) :-
    nonvar(ST),
    ST = [Entry|Rest],
    Entry = st(Pred, _ClauseList, Mode, Measure, Mutex, Solution_Det,
        Size, Relation, Time, Domain),
    output_term_size_trust_info(Size_Analysis, Approx, Resources, Pred,
        Mode, Measure, Mutex, Solution_Det, Size, Relation, Time, Domain),
    output_term_size_analysis(Size_Analysis, Approx, Resources, Rest).

output_term_size_trust_info(Size_Analysis, Approx, Resources, Pred, Mode,
        Measure, Mutex, Solution_Det, Size, Relation, ResourceList,
        Domain) :-
    Pred = F/A,
    functor(Goal, F, A),
    get_predkey(F, A, Key),
    safe_get_vartype(Key, Goal, Call_VarType, Succ_VarType),
    current_symbol_resources(Resources, Cost, ResourceList),
    (
        Approx == o ->
        maplist(order_of_function, Size, Out_Size)
    ;
        Size = Out_Size
    ),
    asserta_fact(inferred(Size_Analysis, Goal, complexity(Call_VarType,
                Succ_VarType, Mode, Measure, Mutex, Solution_Det, Out_Size,
                Relation, Approx, Resources, Cost, Domain))).


:- data time/2.

:- meta_predicate(stat_acc(goal, +, -)).

stat_acc(Goal, What, Time) :-
    stat_no_store(Goal, Time),
    ( retract_fact(time(What, T0)) ->
        true
    ; T0 = 0
    ),
    T is Time + T0,
    assertz_fact(time(What, T)).

record_java_time(RAnal, start) :-
    java_res_analyze(RAnal), !,
    pp_statistics(runtime, _).

record_java_time(RAnal, end) :-
    java_res_analyze(RAnal), !,
    pp_statistics(runtime, [_, T]),
    ( retract_fact(time(RAnal, T0)) ->
        NT is T0 + T
    ;
        NT = T
    ),
    assertz_fact(time(RAnal, NT)).
record_java_time(RAnal, KeyWord) :-
    error_message("Recording stats for ~q option ~q", [RAnal, KeyWord]).

java_res_analyze(size).
java_res_analyze(resources).

output_java_statistics(Approx) :-
    retract_fact(time(size,      STotal)),
    retract_fact(time(resources, RTotal)),
    pplog(analyze_module,
          ['{', Approx, ' JAVA size analysis performed in ',  time(STotal), ' ms}']),
    pplog(analyze_module,
          ['{', Approx, ' JAVA resource analysis performed in ',  time(RTotal), ' ms}']).
output_java_statistics(_) :-
    error_message("Output of Java statistics").
