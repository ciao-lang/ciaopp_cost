:- module(_, [q/1], [assertions, nativeprops, resdefs,
        predefres(res_steps)]).

% Regression case: announce/1 is only called with computer or opponent,
% so its clause announce(draw) is never entered (it is a failing clause
% for that call). The failure cost of that clause made the upper bound
% analysis fail, and no predicate of the module got an upper bound.

:- entry q(X) : var(X).

q(X) :- g(X), announce(X).

g(computer).
g(opponent).

announce(opponent).
announce(computer).
announce(draw).
