:- module(_, [pick/4, min3/2, min2/3], [assertions, nativeprops, regtypes,
        predefres(res_steps)]).

% Regression case: lower bounds that are the minimum of two expressions
% whose order is unknown. The lower bound was one of the two, chosen by
% the size of its expression, which is not a lower bound when the other
% one is smaller.
%
%  - pick/4: the output is A in two clauses and B in another one
%    (pick(c, 5, 2, C) gives C = 2, below the former bound int(A)).
%  - min3/2 and min2/3: is/2 with min/2 (min3(0, Y) gives Y = 0, below
%    the former bound 3; min2(5, 2, Y) gives Y = 2, below int(X)).
%
% Expected: the lower bound of the size of the output is the exact
% minimum, written (E1+E2-abs(E1-E2))/2, both in resources and in
% infercost (steps_ualb).

:- regtype abc/1.
abc(a).
abc(b).
abc(c).

:- entry pick(K, A, B, C) : (abc(K), int(A), int(B), var(C)).
pick(a, A, _, A) :- !.
pick(b, A, _, A) :- !.
pick(_, _, B, B).

:- entry min3(X, Y) : (int(X), var(Y)).
min3(X, Y) :- Y is min(X, 3).

:- entry min2(X, Z, Y) : (int(X), int(Z), var(Y)).
min2(X, Z, Y) :- Y is min(X, Z).
