:- module(_, [fc/0, lt/1, lc/1, loop/1, choose/2],
        [assertions, nativeprops, predefres(res_steps)]).

% The upper bound of a predicate whose clauses are mutually exclusive
% must also count the clauses that are entered and then excluded: their
% heads and the body up to their exclusion point.

% The first clause is entered, does some work and fails (ub 4).
:- entry fc.
fc :- q, fail.
fc :- q.

% The first clause does some work before its test (ub 4, for lt(0)).
:- entry lt(X) : (int(X), ground(X)).
lt(X) :- q, X > 0.
lt(X) :- X =< 0, q.

% A call before the cut (ub 4, for lc(0)).
:- entry lc(X) : (int(X), ground(X)).
lc(X) :- q, X > 0, !.
lc(_) :- q.

% The recursive clause is entered at 0 and fails at its test
% (ub int(K)+2).
:- entry loop(K) : (nnegint(K), ground(K)).
loop(0).
loop(K) :- K > 0, K1 is K-1, loop(K1).

% No clause gets past its test at 0, where both heads are entered
% (ub 2*int(N)+2).
:- entry choose(N, M) : (nnegint(N), var(M)).
choose(N, N) :- N > 0.
choose(N, M) :- N > 0, N1 is N - 1, choose(N1, M).

q.
