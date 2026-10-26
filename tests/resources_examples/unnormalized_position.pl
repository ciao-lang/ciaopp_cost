:- module(_, [mk/2, use/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: L is free when mk/2 is called and not ground when
% it succeeds, and the analysis takes it as an input of mk/2. In
% use/2 nothing then defines the size of L, the second argument of the
% first body literal, on which the size of N and the cost of len2/2
% depend. Such bounds are unknown, and must be the trivial ones: they
% must not mention the argument position (before: size 1$2 for N and
% cost lb 1$2+2, which a caller of use/2 would read as the size of the
% second argument of its own first literal).
%
% Expected: no bound of use/2 mentions a position (N$M): size of N ub
% inf and lb 0, steps ub inf and lb 0. (mk/2 cannot be analyzed and
% gets the trivial bounds too, with a warning.)
%
% In infercost (steps_ualb) the clause of use/2 is the one that cannot
% be analyzed ("unbound input variable"): use/2 must get the trivial
% bounds, and mk/2 and len2/2 their bounds (before, infercost performed
% no cost analysis for the module).

:- entry mk(X, L) : ( atm(X), var(L) ).
mk(X, L) :- L = [X, _].

:- entry use(X, N) : ( atm(X), var(N) ).
use(X, N) :- mk(X, L), len2(L, N).

len2([], 0).
len2([_|L], N) :- len2(L, N0), N is N0+1.
