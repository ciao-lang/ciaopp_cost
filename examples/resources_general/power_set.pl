:- module(_, [powset/2], [assertions, regtypes, nativeprops,resdefs]).

:- use_module(power_set_types, [int_list/1]).

:- load_resource_module(power_set_res).
:- resource output_elements.
:- head_cost(ub, output_elements, delta_output_elements).
:- literal_cost(ub, output_elements, 0).

:- entry powset(A, B) : int_list * var.

powset([],    [[]]).
powset([X|L], P) :-
    powset(L, P0),
    append_elements(P0, X, P, P0).

append_elements([],     _X, T,      T).
append_elements([L|Ls], X,  [R|Rs], T) :-
    append_element(L, X, R),
    append_elements(Ls, X, Rs, T).

append_element(L, X, [X|L]).
