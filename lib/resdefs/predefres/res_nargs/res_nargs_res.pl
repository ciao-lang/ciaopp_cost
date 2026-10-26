:- module(_, [f_nargs/2], [assertions]).

% Library that provides access to predicate characteristics.
:- use_module(library(resdefs/res_litinfo)).

f_nargs(LitInfo, Cost) :-
    % Get head in Pred.
    litinfo_get_lit(LitInfo, Pred),
    % Cost is the number of arguments (arity) in the head.
    functor(Pred, _, Cost).
