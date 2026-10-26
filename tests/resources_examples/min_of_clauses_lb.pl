:- module(_, [sel/4, q/3], [assertions, nativeprops, regtypes,
        predefres(res_steps)]).

% Regression case: the lower bound of a predicate whose clauses give
% incomparable bounds (their order is unknown). The lower bound was the
% bound of one of the clauses, which is not a lower bound when another
% clause gives a smaller value.
%
%  - sel/4: the size of the output is int(A) in two clauses and int(B)
%    in the third one; the lower bound was int(B), but sel(a, 0, 5, C)
%    gives C = 0.
%  - q/3: the clauses cost length(X)+2 and length(Y)+2; the lower bound
%    was length(Y)+2, but q(a, [], [y,y,y]) costs 2.
%
% Expected: the minimum of the bounds of the clauses, written
% (E1+E2-abs(E1-E2))/2, both in resources and in infercost
% (steps_ualb).

:- regtype abc/1.
abc(a).
abc(b).
abc(c).

:- entry sel(K, A, B, C) : (abc(K), int(A), int(B), var(C)).
sel(a, A, _, A).
sel(b, A, _, A).
sel(c, _, B, B).

:- regtype ab/1.
ab(a).
ab(b).

:- entry q(K, X, Y) : (ab(K), list(atm, X), list(atm, Y)).
q(a, X, _) :- len(X).
q(b, _, Y) :- len(Y).

len([]).
len([_|T]) :- len(T).
