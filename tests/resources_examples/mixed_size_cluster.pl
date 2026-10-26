:- module(_, [p/2, perm/2], [assertions, nativeprops,
        predefres(res_steps)]).

% Regression case: a cluster of clauses that are not mutually exclusive,
% where a clause with a constant input (input size) is next to a clause
% with a variable input. The upper bound was inf, because the clauses
% of a cluster had to have the same input sizes.
%
%  - p/2: p(a, Y) and p(_, b) can both succeed for X = a; the true upper
%    bound is 3 steps.
%  - perm/2 (Debray and Lin, TOPLAS 1993): perm([], []) and
%    perm(X, [R|Rs]) can both be entered for X = []; the true cost is
%    2, 5, 15, 52, ... for lists of length 0, 1, 2, 3, ...
%
% Expected: the clause with the constant input gives an equation for
% that input size (with the other clause evaluated at it), so p/2 gets
% the upper bound 3 and perm/2 a finite one (2, 5, 15, 52, ... at
% lengths 0, 1, 2, 3, ...), both in resources and in infercost
% (steps_ualb).

:- entry p(X, Y) : (atm(X), ground(X), var(Y)).

p(a, Y) :- q(Y).
p(_, b).

q(b).

:- entry perm(L, R) : (list(L), ground(L), var(R)).

perm([], []).
perm(X, [R|Rs]) :- select(R, X, Y), perm(Y, Rs).

select(X, [X|Xs], Xs).
select(X, [Y|Ys], [Y|Zs]) :- select(X, Ys, Zs).
