:- module(_, [g2/2, g9/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: a unification of two free variables, each of them
% defined only by that unification. The size analysis asked for the
% size of each side in terms of the other one and did not terminate
% (before, analyze(resources) never answered).
%
%  - g2/2: R = S, then S is unified with T, which app/3 binds later.
%  - g9/2: the same with an integer.
%
% Expected: the analysis terminates; steps = length(L)+2 for g2/2 and
% 1 for g9/2 (exact). The sizes of R are not inferred (lb 0, ub inf).

:- entry g2(L, R) : ( list(num, L), var(R) ).
g2(L, R) :- R = S, S = T, app(L, L, T).

:- entry g9(N, R) : ( int(N), var(R) ).
g9(N, R) :- R = S, S = M, M is N + 1.

app([], L, L).
app([H|T], L, [H|R]) :- app(T, L, R).
