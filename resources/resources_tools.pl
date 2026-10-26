:- module(_, [], [assertions]).

:- doc(author, "Edison Mera").
:- doc(author, "V@'{i}ctor P@'{e}rez").

:- doc(module, "This module contains useful predicates to get
    resource information given by the analysis.").

:- use_module(library(messages), [warning_message/2]).
:- use_module(library(terms)).
:- use_module(library(hiordlib), [foldl/4]).
:- use_module(library(lists), [length/2, nth/3]).
:- use_module(engine(internals), [module_concat/3]).

:- use_module(ciaopp(infer/infer_db)).

:- use_module(resources(resources_basic)).
:- use_module(resources(resources_eval)).
:- use_module(resources(top_res/utility_res), [partition_members/5]).

:- export(verify_modes/2).
verify_modes([],           []).
verify_modes([Mode|Modes], [Arg|Args]) :-
    verify_mode(Mode, Arg),
    verify_modes(Modes, Args).

:- export(verify_mode/2).
verify_mode('+', Arg) :-
    ground(Arg).
verify_mode('-', Arg) :-
    var(Arg).

:- export(apply_cost_metrics/4).
apply_cost_metrics([],               [],              [],             []).
apply_cost_metrics([Metric|Metrics], [N|UsedMetrics], [Value|Values], Datas) :-
    ( N == 0 ->
        Datas = Datas1
    ; apply_cost_metric(Metric, Value, Data),
        Datas = [Data|Datas1]
    ),
    apply_cost_metrics(Metrics, UsedMetrics, Values, Datas1).

:- use_module(resources(size_res/ground_size_res), [ground_size/2]).

apply_cost_metric(length, Value, Data) :-
    length(Value, Data),
    !.
apply_cost_metric(void, _Value, 0) :- !.
apply_cost_metric(size, Value,  Data) :-
    ground_size(Value, Data),
    !.
apply_cost_metric(_, Value, Value).

apply_data_to_terms(Data, Terms, UsedMetrics, Line) :-
    TermData0 =.. [metrics|Data],
    TermData = data([], TermData0, UsedMetrics),
    eval_term(Terms, TermData, Line).

:- export(evaluate_resources/4).
evaluate_resources(Pred, Approx, Resources, Values) :-
    Pred = Module: Predicate,
    functor(Predicate, Name, NumArgs),
    Predicate =.. [Name|Args],
    module_concat(Module, Name, ModName),
    functor(PredName, ModName, NumArgs),
    inferred(resources, PredName, complexity(_Call_VarType,
            _Succ_VarType, Modes, Metrics, _Mutex, _Solution_Det,
            _Out_Size, _Relation, Approx, Resources0,
            CostFunctions0, _Domain)),
    map_resources(Resources0, CostFunctions0, Resources, CostFunctions),
    verify_modes(Modes, Args),
    mark_used_metrics(Metrics, CostFunctions, UsedMetrics, _),
    apply_cost_metrics(Metrics, UsedMetrics, Args, Sizes),
    apply_data_to_terms(Sizes, CostFunctions, UsedMetrics, Values).

map_resources(InferredResources,InferredCostFunctions,Resources,CostFunctions) :-
    partition_members(InferredResources, InferredCostFunctions, Resources,
                      CostFunctions, NotFound),
    ( NotFound == [] ->
        true
    ;
        warning_message("Resources ~q not found.", NotFound) ).
