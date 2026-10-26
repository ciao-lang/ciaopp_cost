:- module(_, [q/2], [assertions, regtypes, nativeprops, resdefs]).

% Regression case: the size of the output of q/2 follows the
% divide-and-conquer recurrence R(x) = 3*R((x-1)/2) + 1, R(0) = 1,
% whose solution at the points that reach the base case (x = 2**k-1)
% is 1.5*(x+1)**log2(3) - 0.5 (e.g., R(1) = 4, R(3) = 13, R(63) = 1093).
%
% Expected: a size ub for R that is not below that solution (before,
% 0.5*(x+1)**1.585 + x**1.585 + 0.5, which is 3 for x = 1).
%
% The resource nocost makes every cost 0: this test is about sizes
% only (in the cost bounds, the head of the first clause, which is
% entered at every level, would not be counted).

:- resource nocost.
:- head_cost(ub, nocost, 0).
:- head_cost(lb, nocost, 0).
:- literal_cost(ub, nocost, 0).
:- literal_cost(lb, nocost, 0).
:- trust_default + cost(ub, nocost, 0).
:- trust_default + cost(lb, nocost, 0).

:- entry q(N, R) : ( num(N), var(R) ).
q(N, 1) :- N =:= 0.
q(N, R) :- N > 0, M is (N-1)/2, q(M, R1), R is 3*R1 + 1.
