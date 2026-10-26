:- module(resources_eval, [], [assertions]).

:- doc(author, "Edison Mera").
:- doc(author, "V@'{i}ctor P@'{e}rez").

:- use_module(library(lists), [member/2, nth/3]).
:- use_module(library(hiordlib), [maplist/3]).
:- use_module(engine(messages_basic), [message/2]).

:- use_module(resources(algebraic_res/simpl_form_res), [simplification/2]).

:- export(eval_term/3).
eval_term(Term, _Data, _Value) :-
    \+ ground(Term),
    !,
    throw(error(type_error(ground, Term), eval_term/3 -1)).
eval_term(Term, Data, Value) :-
    expr_eval_list(Term, Data, Value0),
    maplist(simplification,Value0,Value).

:- export(expr_eval_list/3).
expr_eval_list(Terms, Data, Values) :-
    maplist(expr_eval(Data), Terms, Values).

expr_eval(Data, resource(ResourceName, Expr),
           resource(ResourceName, Value)) :-
    message(warning, ['Evaluation of resource is not efficient!!!']),
    expr_eval(Expr, Data, Value).

expr_eval(Data, Expr, Value) :-
    expr_replace(Expr, Data, Value),
    !.

expr_replace(inf, _Data, 0.Inf).
expr_replace($(0, N), data(_Extra, Data, UsedMetrics), Value) :-
    !,
    nth(N,         UsedMetrics, DataIndex),
    arg(DataIndex, Data,        Value).
expr_replace($(Label), data(Extra, _Data, _UsedMetrics), Value) :-
    member(v($(Label), Value), Extra),
    !.
expr_replace(Expr, Data, Value) :-
    Expr =.. [F|Args0],
    expr_eval_list(Args0, Data, Args),
    Value =.. [F|Args].
