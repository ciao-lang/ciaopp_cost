:- module(_, [z/2, c/2, e/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: lower bounds of recurrences on the size of a term
% (its number of nodes), f(n) = f(n1) + ... + f(nk) + g, where n1,...,nk
% are the sizes of arguments of the term. Their solvers give upper
% bounds (e.g., max(g,f(1))*n), which are not lower bounds (before, the
% size lb of the three outputs was size(T), although z/2 always returns
% 0 and e/2 the number of n/2 nodes of the tree).
%
% Expected: int(N) lb 0 and ub size(T) for z/2 and e/2; int(N) =
% size(T) (lb and ub, exact) for c/2, which counts the nodes of T.

:- entry z/2 : gnd * var.
z(a, 0).
z([], 0).
z([X|Xs], N) :- z(X, N1), z(Xs, N2), N is N1+N2.

:- entry c/2 : gnd * var.
c(a, 1).
c([], 1).
c([X|Xs], N) :- c(X, N1), c(Xs, N2), N is N1+N2+1.

:- entry e/2 : gnd * var.
e(l, 0).
e(n(L,R), N) :- e(L, N1), e(R, N2), N is N1+N2+1.
