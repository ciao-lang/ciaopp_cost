:- module(_,[pi_mc/2],
          [assertions,
           regtypes,
           nativeprops,
           predefres(res_arith),
           basicmodes
          ]).

:- use_module(library(random),[random/1]).

:- doc(title,"Pi Estimation using the Monte Carlo Method").

:- entry pi_mc/2:num*var.

pi_mc(N,Pi):-
    pi_mc_count(N,Count),
    Pi is 4* Count/N.

pi_mc_count(N,Pi):-
    pi_mc_count_(N,0,Pi).

pi_mc_count_(0,L,L).
pi_mc_count_(N,L,Pi):-
    N>0,
    N1 is N - 1,
    random(X),
    random(Y),
    Q is X*X + Y*Y,
    (Q < 1 ->
     L1 is L + 1
    ;
     L1 is L
    ),
    pi_mc_count_(N1,L1,Pi).


:- trust pred random(_A)
         : var(_A)
        => ( num(_A), size(ub,A,1), size(lb,A,0) )
         + ( not_fails, is_det).
