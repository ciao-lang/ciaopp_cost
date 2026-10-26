:- module(_, [f_calls/3], [assertions]).

% Library that provides access to predicate characteristics.
:- use_module(library(resdefs/res_litinfo)).

f_calls(Calls_Res_Pred, Head, Cost) :-
    litinfo_get_lit(Head, Head_Pred),
    (Head_Pred == Calls_Res_Pred -> Cost = 1 ; Cost = 0).
