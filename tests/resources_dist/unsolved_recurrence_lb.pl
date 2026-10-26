:- module(_, [c/2, r/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: recurrences that the analysis cannot solve. Their
% solution is inf, which is not a lower bound: the lower bounds must be
% 0 (before, cost(lb,steps,inf) for c/2 and size(lb,int,Z,inf) for r/2).
%
%  - c/2: C(a,b) = C(b,a-1) + 1, C(0,b) = 1. The arguments swap, and no
%    type of equation on two indices matches. It takes
%    2*min(length(A),length(B))+1 or +2 steps.
%  - r/2: the two recursive clauses have different input sizes (0 and
%    int(N)-1), so the sizes are not computed. Z is always 0.
%
% Expected: steps lb 0 and ub inf for c/2; int(Z) lb 0 and ub inf for
% r/2.

:- entry c(A, B) : ( list(A), ground(A), list(B), ground(B) ).
c([], _).
c([_|T], L) :- c(L, T).

:- entry r(N, Z) : ( nnegint(N), var(Z) ).
r(0, 0).
r(1, Z) :- r(0, Z).
r(N, Z) :- N > 1, N1 is N-1, r(N1, Z).
