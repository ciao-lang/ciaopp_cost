:- module(_, [], [assertions, nativeprops, regtypes, resdefs,
                  predefres(res_all), predefres(res_steps)]).

%
% Tests whether resources can infer that the size of the second
% argument at the exit of q/2 is 0.
%

:- regtype bool/1.
bool(true).
bool(false).

:- entry p(A,B) : ( bool(A), var(B) ).
p(A,B) :-
    q(A,B),
    r(B).

q(false,100) :- fail.
q(true,0).

r(0) :- !.
r(A) :-
    A1 is A - 1,
    r(A1).
