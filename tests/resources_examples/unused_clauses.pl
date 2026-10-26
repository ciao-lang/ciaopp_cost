:- module(_, [], [assertions, resdefs, predefres(res_steps)]).

:- entry p/1 : list(num).

p(X) :- s(X), r(a,X).

s([]).
s([_|X]) :- s(X).

r(a,10) :- s([1,2,3]).
r(a,X) :- s(X).
r(b,[]).
r(c,X) :- s(X).
