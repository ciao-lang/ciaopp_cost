:- module(_, [p/2, p2/2, p3/2, a/3], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: recurrences on two indices in which one index
% decreases by one and the other one, y, changes to y+d, with a single
% boundary condition. Their closed form, f(x,y) = g(y+d*x) + ..., holds
% only if the boundary condition is on the index that decreases by one
% (f(0,y) = g(y)) and y does not decrease (d >= 0). Otherwise the
% bounds must be the trivial ones.
%
%  - p/2: the boundary is on the other index (before: steps ub
%    length(A)-length(B)+2, which is 3 for p([1,2,3],[1,2]), that takes
%    5 steps). Expected: steps ub inf.
%  - p2/2: d = -2 (before: steps ub length(B)-length(A)+2, which is
%    negative for p2([1,2,3],[])). Expected: steps ub inf.
%  - p3/2: d = 2. Expected (exact): steps = length(B)+3*length(A)+2.
%  - a/3: d = 2. Expected (exact): steps = length(A)+1,
%    length(C) = length(B)+2*length(A).

:- entry p(A, B) : ( list(A), list(B), ground(A), ground(B) ).
p([_|L], [_,_|M]) :- p(L, M).
p(L, []) :- len(L).

:- entry p2(A, B) : ( list(A), list(B), ground(A), ground(B) ).
p2([], M) :- len(M).
p2([_|L], [_,_|M]) :- p2(L, M).

:- entry p3(A, B) : ( list(A), list(B), ground(A), ground(B) ).
p3([], M) :- len(M).
p3([_|L], M) :- p3(L, [a,a|M]).

:- entry a(A, B, C) : ( list(A), list(B), ground(A), ground(B), var(C) ).
a([], M, M).
a([X|L], M, R) :- a(L, [X,X|M], R).

len([]).
len([_|T]) :- len(T).
