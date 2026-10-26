:- module(_, [p/8], [assertions, resdefs,
                     predefres(res_steps), predefres(res_all)]).

:- entry p(A,B,C,D,E,F,G,H) : ( nnegint(A), num(B), num(C), num(D), num(E),
                                num(F), num(G), var(H) ).

p(0,B,C,D,E,F,G,H) :- !,
    H is B+C*D+log(E)*F-G.
p(A,B,C,D,E,F,G,H) :-
    A1 is A - 1,
    B1 is B + 1,
    C1 is 2*C+3,
    D1 is 3*D+3,
    E1 is E + 5,
    F1 is F - 3,
    G1 is 2*G,
    p(A1,B1,C1,D1,E1,F1,G1,H1),
    H is 2*H1.
