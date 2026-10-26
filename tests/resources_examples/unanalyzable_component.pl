:- module(_, [len/2, mk/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: the argument dependency graph of mk/2 cannot be
% built (L is bound to a term with a free variable: "unbound input
% variable"), so mk/2 cannot be analyzed. It must get the trivial
% bounds (ub inf, lb 0), with a warning, and the rest of the module
% (len/2, which is unrelated) must still be analyzed (before, no
% predicate of the module got any cost bound: "no cost analysis
% performed").
%
% Expected: mk/2: steps ub inf, lb 0. len/2: exact bounds,
% steps = length(L)+1, int(N) = length(L).

:- entry len(L, N) : ( list(L), ground(L), var(N) ).
len([], 0).
len([_|L], N) :- len(L, N0), N is N0+1.

:- entry mk(X, L) : ( atm(X), var(L) ).
mk(X, L) :- L = [X, _].
