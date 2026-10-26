:- module(_, [e/3, c/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: recurrences in which two indices decrease by one,
% with a boundary condition for each index: f(x,y) = f(x-1,y-1) + d,
% f(0,y) = g1(y), f(x,0) = g2(x). They are solved along each index as
% if the other one did not change (g1(y)+d*x and g2(x)+d*y). The
% maximum of both is an upper bound, but their minimum is not a lower
% bound (before, the size lb of R in e/3 was length(Xs)+length(Ys),
% which is 2 for e([1],[1],R), where R = [1]; and the steps lb of c/2
% was length(Xs)+length(Ys)+2, which is 4 for c([1],[1]), that takes 3
% steps).
%
% Expected: the lower bounds of the size of R in e/3 and of the steps
% of e/3 and c/2 are 0. Upper bounds as before: length(R) =<
% length(Xs)+length(Ys)+1.

:- entry e(Xs, Ys, R) : ( list(num, Xs), list(num, Ys), var(R) ).
e([], Ys, Ys).
e([X|Xs], [], [X,X|Xs]).
e([X|Xs], [_|Ys], [X|R]) :- e(Xs, Ys, R).

:- entry c(Xs, Ys) : ( list(num, Xs), list(num, Ys) ).
c([], Ys) :- len(Ys).
c([X|Xs], []) :- len([X|Xs]), len([X|Xs]).
c([_|Xs], [_|Ys]) :- c(Xs, Ys).

len([]).
len([_|T]) :- len(T).
