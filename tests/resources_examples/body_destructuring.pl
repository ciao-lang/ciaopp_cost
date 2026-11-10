:- module(_, [p/2, q/2, b/1], [assertions, nativeprops,
        predefres(res_steps)]).

% Regression case: a list taken apart by a unification in the body. The
% arguments of =/2 got the default measure and =/2 had no size relation,
% so T had no size and the upper bound of the cost was inf.
%
%  - p/2: the list is taken apart in the body, before a cut. The cost is
%    length(L)+2: for L = [] the first clause is entered and fails at
%    L = [_|T].
%  - q/2: the same predicate with the list taken apart in the head
%    (length(L)+1 steps).
%  - b/1: the list is taken apart in the body, without a cut
%    (length(L)+2 steps).

:- entry p(L, R) : (list(L), ground(L), var(R)).
p(L, R) :- L = [_|T], !, p(T, R).
p([], done).

:- entry q(L, R) : (list(L), ground(L), var(R)).
q([_|T], R) :- !, q(T, R).
q([], done).

:- entry b(L) : (list(num, L), ground(L)).
b(L) :- L = [_|T], b(T).
b([]).
