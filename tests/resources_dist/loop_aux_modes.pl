:- module(_, [rev/2, pos/2], [assertions, nativeprops, fsyntax, hiord, loops,
        statevars, predefres(res_steps)]).

% Regression case: modes of the auxiliary clauses of imperative loops.
% gather_modes/4 took the variables of a clause from its dictionary,
% which is empty for the auxiliary clauses of the loops package ($pa
% and $disj predicates), so no analysis information was found and every
% argument got mode +. Those predicates then had no outputs, and no size
% was inferred for them.
%
%  - rev/2: a loop that accumulates the elements of a list.
%  - pos/2: the same with an if in the body of the loop.
%
% Expected: the auxiliary predicates get modes with outputs, and sizes
% for them; for the if of pos/2 ($disj predicate), the length of the
% accumulator after the if is between the length before it and that
% length plus one.

:- entry rev(L, R) : (list(num, L), ground(L), var(R)).

rev(L, R) :-
    Acc := [],
    for (E in list(L)) { Acc := [E|Acc] },
    R = Acc.

:- entry pos(L, R) : (list(num, L), ground(L), var(R)).

pos(L, R) :-
    Acc := [],
    for (E in list(L)) { if (E > 0) { Acc := [E|Acc] } },
    R = Acc.
