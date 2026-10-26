:- module(_, [f/8], [assertions, resdefs,
                     predefres(res_steps), predefres(res_all)]).

:- entry f(X,Y0,Y1,Y2,Y3,Y4,Y5,R)
   : ( nnegint(X), num(Y0), num(Y1), num(Y2), num(Y3), num(Y4), num(Y5),
       var(R) ).

f(0, Y0, Y1, Y2, Y3, Y4, Y5, R) :- !,
    R is Y0*log(Y1) + Y2*Y3*Y4 + Y5.
f(X, Y0, Y1, Y2, Y3, Y4, Y5, R1) :-
    X1 is X - 1,
    DY0 is Y0 + 1,
    DY1 is Y1 + 2,
    DY2 is Y2 + 3,
    DY3 is Y3 + 4,
    DY4 is Y4 + 5,
    DY5 is Y5 - 2,
    f(X1, DY0, DY1, DY2, DY3, DY4, DY5, R0),
    R1 is R0*3.
