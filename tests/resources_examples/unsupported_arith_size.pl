:- module(_, [app/3, half/2, md/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: the output sizes of half/2 and md/2 are given by
% functions that the size analysis does not support ((//)/2 and mod/2;
% also abs/1, gcd/2, ...). Their sizes must then be the trivial ones
% (ub inf, lb 0), and the rest of the module must still be analyzed
% (before, the analysis of the whole module failed, without any
% message in resources).
%
% Expected: half/2 and md/2: size ub inf, lb 0, steps 1. app/3: exact
% bounds, steps = length(X)+1, length(Z) = length(X)+length(Y).

:- entry half(X, Y) : ( int(X), ground(X), var(Y) ).
half(X, Y) :- Y is X // 2.

:- entry md(X, Y) : ( int(X), ground(X), var(Y) ).
md(X, Y) :- Y is X mod 7.

% Unrelated to half/2 and md/2.
:- entry app(X, Y, Z) : ( list(X), ground(X), list(Y), ground(Y), var(Z) ).
app([], L, L).
app([H|T], L, [H|R]) :- app(T, L, R).
