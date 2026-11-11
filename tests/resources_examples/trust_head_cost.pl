:- module(_, [p/2], [assertions, nativeprops, regtypes, resdefs]).

% Regression case: a head_cost given for one predicate in a trust
% replaces the one of the module for that predicate. Both were taken,
% their minimum for upper bounds and their maximum for lower bounds,
% so app/3 got an upper bound below its cost (and below its lower
% bound).

:- resource r.
:- head_cost(ub, r, 2).
:- head_cost(lb, r, 2).
:- literal_cost(ub, r, 0).
:- literal_cost(lb, r, 0).

:- entry p(X, Y) : (list(X), ground(X), var(Y)).

:- trust comp app(X, Y, Z) + (head_cost(ub, r, 1), head_cost(lb, r, 1)).

p(X, Y) :- app(X, X, Y).

app([], L, L).
app([H|L], L1, [H|R]) :- app(L, L1, R).
