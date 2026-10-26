:- module(_, [p/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: p/2 backtracks over all the solutions of mem/2 for
% each element of T, so its cost is a geometric sum whose ratio
% depends on length(L) (the number of solutions of mem/2). The closed
% form of the sum divides by ratio-1, so it cannot be used when the
% ratio is not a number (it is 1 for some L), and the sum must be left
% unsimplified.
%
% Expected: a cost ub for p/2 that is defined for every length of T
% and L (before, it was undefined for some L).

:- entry p(T, L) : ( list(num, T), list(num, L) ).
p([], _).
p([_|T], L) :- mem(L, _), p(T, L).

mem([X|_], X).
mem([_|T], X) :- mem(T, X).
