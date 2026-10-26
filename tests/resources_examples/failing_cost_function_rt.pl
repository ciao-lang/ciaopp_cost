:- module(_, [f_not_p/2], [assertions]).

:- use_module(library(resdefs/res_litinfo)).

% Cost function for failing_cost_function.pl: 1 for every clause head
% except those of p/1, for which it fails.
f_not_p(LitInfo, 1) :-
    litinfo_get_lit(LitInfo, H),
    functor(H, F, _),
    \+ atom_concat(_, ':p', F).
