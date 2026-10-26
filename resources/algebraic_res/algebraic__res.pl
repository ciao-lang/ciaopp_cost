:- module(algebraic__res,
        [
            add_expr/3,
            divide_expr/3,
            exp_expr/3,
            factorial_expr/2,
            log_expr/3,
            multiply_expr/3,
            subtract_expr/3,
            add_factor/3,
            add_factors/3,
            add_terms/3,
            abs_expr/2
        ], [assertions, nativeprops]).

:- doc(author, "Pedro L@'{o}pez (CiaoPP integration, fixes in 2026)").
:- doc(author, "Edison Mera (resources version)").
:- doc(author, "V@'{i}ctor P@'{e}rez").

%
%  This file contains the procedures for performing algebraic computations
%  in normal-form.
%

:- use_module(library(hiordlib), [foldl/4, maplist/3]).
:- use_module(library(sets), [insert/3, ord_delete/3]).

:- use_module(resources(algebraic_res/normal_form_res), [normal_form/2]).
:- use_module(resources(algebraic_res/general_form_res), [general_form/2]).
:- use_module(resources(algebraic_res/arithm_opers_res),
              [exp/2, factorial/2, pow/3, log/2, logar/3]).

%% The version comment(s) below can be moved elsewhere in the file.
%% Subsequent comments will be placed above the last one inserted.
%% Note that the "assertions" library needs to be included in order
%% to support the ":- doc(_,_)." declarations.



%
%  add two normal-form expressions.
%

add_expr(_,   bot, bot) :- !.
add_expr(bot, A2,  bot) :-
    A2 \== bot,
    !.
add_expr(A1, inf, inf) :-
    A1 \== bot,
    !.
add_expr(inf, A2, inf) :-
    A2 \== bot,
    A2 \== inf.
add_expr(expr(T1, F1), expr(T2, F2), expr(T, F)) :-
    add_terms(T1, T2, T),
    add_factors(F1, F2, F).

%
%  add two normal-form terms.
%
add_terms(T1, [], T1) :- !.
add_terms([], T2, T2) :-
    T2 \== [].
add_terms([T|T1], T2, NT) :-
    T2 \== [],
    add_terms(T1, T2, Ts),
    add_term(Ts, T, NT).

add_term([],                T,            [T]).
add_term([term(T1, C1)|Ts], term(T2, C2), NT) :-
    T1 == T2,
    !,
    add_factors(C1, C2, C),
    ( C == [] ->
        NT = Ts;
        NT = [term(T1, C)|Ts] ).
add_term([term(T1, C1)|Ts], term(T2, C2), [term(T2, C2), term(T1, C1)|Ts]) :-
    T1 @< T2,
    !.
add_term([term(T1, C1)|Ts1], term(T2, C2), [term(T1, C1)|Ts]) :-
    T1 @> T2,
    add_term(Ts1, term(T2, C2), Ts).

%
%  add two normal-form factors.
%
add_factors(F1, [], F1) :- !.
add_factors([], F2, F2) :-
    F2 \== [].
add_factors([F|F1], F2, NF) :-
    F2 \== [],
    add_factors(F1, F2, Fs),
    add_factor(Fs, F, NF).

add_factor([],                  F,              [F]).
add_factor([factor(F1, C1)|Fs], factor(F2, C2), NF) :-
    F1 == F2,
    C is C1+C2,
    !,
    ( C =:= 0 ->
        NF = Fs;
        NF = [factor(F1, C)|Fs] ).
add_factor([factor(F1, C1)|Fs], factor(F2, C2), [factor(F2, C2),
            factor(F1, C1)|Fs]) :-
    F1 @< F2,
    !.
add_factor([factor(F1, C1)|Fs1], factor(F2, C2), [factor(F1, C1)|Fs]) :-
    F1 @> F2,
    add_factor(Fs1, factor(F2, C2), Fs).

%
%  Subtract two normal-form expressions.
%
subtract_expr(_,   bot, bot) :- !.
subtract_expr(bot, A2,  bot) :-
    A2 \== bot,
    !.
subtract_expr(A1, inf, bot) :-
    A1 \== bot,
    !.
subtract_expr(inf, A2, inf) :-
    A2 \== bot,
    A2 \== inf,
    !.
subtract_expr(E1, E2, E) :-
    Minus1 is -1,
    normal_form(Minus1, MinusOne),
    multiply_expr(MinusOne, E2, E3),
    add_expr(E1, E3, E).

%
%  multiply two normal-form expressions.
%

multiply_expr(_,   bot, bot) :- !.
multiply_expr(bot, A2,  bot) :-
    A2 \== bot,
    !.
multiply_expr(A1, inf, inf) :-
    A1 \== bot,
    !.
multiply_expr(inf, A2, inf) :-
    A2 \== bot,
    A2 \== inf.
multiply_expr(expr(T1, F1), expr(T2, F2), expr(T, F)) :-
    multiply_terms(T1, T2, T3),
    multiply_term_factor(T1, F2, T4),
    multiply_term_factor(T2, F1, T5),
    add_terms(T3, T4, T6),
    add_terms(T5, T6, T),
    multiply_factors(F1, F2, F).

%
%  multiply two normal-form terms.
%
multiply_terms(_,  [], []) :- !.
multiply_terms([], T2, []) :-
    T2 \== [].
multiply_terms([T|T1], T2, NT) :-
    T2 \== [],
    multiply_term(T2, T, T3),
    multiply_terms(T1, T2, T4),
    add_terms(T3, T4, NT).

multiply_term([],                 _,            []).
multiply_term([term(P1, F1)|Ts1], term(P2, F2), [term(P, F)|Ts]) :-
    multiply_factors(F1, F2, F),
    multiply_primaries(P1, P2, P),
    multiply_term(Ts1, term(P2, F2), Ts).

%
%  multiply two normal-form primaries.
%
multiply_primaries(P1, [], P1).
multiply_primaries([], P2, P2) :-
    P2 \== [].
multiply_primaries([P|P1], P2, NP) :-
    P2 \== [],
    multiply_primaries(P1, P2, Ps),
    multiply_primary(Ps, P, NP).

multiply_primary(Ps, P, NP) :-
    multiply_primary(Ps, P, Done, TP),
    ( Done == 1 ->
        NP = TP;
        insert(Ps, P, NP) ).

:- push_prolog_flag(multi_arity_warnings, off).

% The base of the power of a primary P1 is the normal-form expression
% with P1 as its only term: expr([term([P1],[factor([],1)])],[]).
multiply_primary([], _, 0, []).
multiply_primary([P1|Ps], P1, 1, [exp(expr([term([P1], [factor([], 1)])], []),
                expr([], [factor([], 2)]))|Ps]) :-
    functor(P1, F, N),
    (F, N) \== (exp, 2).
multiply_primary([exp(P1, C1)|Ps], exp(P1, C2), 1, [exp(P1, C)|Ps]) :-
    add_expr(C1, C2, C).
multiply_primary([P1|Ps], exp(Expr, Exp), 1,
        [exp(Expr, NExp)|Ps]) :-
    Expr = expr([term([P1], [factor([], 1)])], []),
    normal_form(1, One),
    add_expr(One, Exp, NExp).
multiply_primary([exp(Expr, Exp)|Ps], P1, 1,
        [exp(Expr, NExp)|Ps]) :-
    Expr = expr([term([P1], [factor([], 1)])], []),
    normal_form(1, One),
    add_expr(One, Exp, NExp).
multiply_primary([P1|Ps1], P2, Done, [P1|Ps]) :-
    functor(P1, F1, N1),
    (F1, N1) \== (exp, 2),
    functor(P2, F2, N2),
    (F2, N2) \== (exp, 2),
    P1 \== P2,
    multiply_primary(Ps1, P2, Done, Ps).
multiply_primary([exp(P1, C1)|Ps1], exp(P2, C2), Done, [exp(P1, C1)|Ps]) :-
    P1 \== P2,
    multiply_primary(Ps1, exp(P2, C2), Done, Ps).
multiply_primary([P1|Ps1], exp(Expr, Exp), Done, [P1|Ps]) :-
    Expr \== expr([term([P1], [factor([], 1)])], []),
    multiply_primary(Ps1, exp(Expr, Exp), Done, Ps).
multiply_primary([exp(Expr, Exp)|Ps1], P1, Done, [exp(Expr, Exp)|Ps]) :-
    Expr \== expr([term([P1], [factor([], 1)])], []),
    multiply_primary(Ps1, P1, Done, Ps).

%
%  multiply a normal-form term and a normal-form factor.
%
multiply_term_factor(_,  [], []) :- !.
multiply_term_factor([], F2, []) :-
    F2 \== [].
multiply_term_factor([term(T, F1)|Ts1], F2, [term(T, F)|Ts]) :-
    F2 \== [],
    multiply_factors(F1, F2, F),
    multiply_term_factor(Ts1, F2, Ts).

%
%  multiply two normal-form factors.
%
multiply_factors(_,  [], []) :- !.
multiply_factors([], F2, []) :-
    F2 \== [].
multiply_factors([F|F1], F2, NF) :-
    F2 \== [],
    multiply_factor(F2, F, F3),
    multiply_factors(F1, F2, F4),
    add_factors(F3, F4, NF).

multiply_factor([],                   _,              []).
multiply_factor([factor(I1, C1)|Fs1], factor(I2, C2), [factor(I, C)|Fs]) :-
    C is C1*C2,
    multiply_items(I1, I2, I),
    multiply_factor(Fs1, factor(I2, C2), Fs).

%
%  multiply two normal-form items.
%
multiply_items(I1, [], I1) :- !.
multiply_items([], I2, I2) :-
    I2 \== [].
multiply_items([I|I1], I2, NI) :-
    I2 \== [],
    multiply_items(I1, I2, Is),
    multiply_item(Is, I, NI).

multiply_item(Is, I, NI) :-
    multiply_item(Is, I, Done, TI),
    ( Done == 1 ->
        NI = TI;
        insert(Is, I, NI) ).

multiply_item([], _, 0, []).
multiply_item([I1|Is], I1, 1, [exp(expr([], [factor([I1], 1)]),
                expr([], [factor([], 2)]))|Is]) :-
    functor(I1, F, N),
    (F, N) \== (exp, 2).
multiply_item([exp(I1, C1)|Is], exp(I1, C2), 1,
        [exp(I1, C)|Is]) :-
    add_expr(C1, C2, C).
multiply_item([I1|Is], exp(Expr, Exp), 1, [exp(Expr, NExp)|Is]) :-
    Expr = expr([], [factor([I1], 1)]),
    normal_form(1, One),
    add_expr(One, Exp, NExp).
multiply_item([exp(Expr, Exp)|Is], I1, 1, [exp(Expr, NExp)|Is]) :-
    Expr = expr([], [factor([I1], 1)]),
    normal_form(1, One),
    add_expr(One, Exp, NExp).
multiply_item([I1|Is1], I2, Done, [I1|Is]) :-
    functor(I1, F1, N1),
    (F1, N1) \== (exp, 2),
    functor(I2, F2, N2),
    (F2, N2) \== (exp, 2),
    I1 \== I2,
    multiply_item(Is1, I2, Done, Is).
multiply_item([exp(I1, C1)|Is1], exp(I2, C2), Done,
        [exp(I1, C1)|Is]) :-
    I1 \== I2,
    multiply_item(Is1, exp(I2, C2), Done, Is).
multiply_item([I1|Is1], exp(Expr, Exp), Done, [I1|Is]) :-
    Expr \== expr([], [factor([I1], 1)]),
    multiply_item(Is1, exp(Expr, Exp), Done, Is).
multiply_item([exp(Expr, Exp)|Is1], I1, Done,
        [exp(Expr, Exp)|Is]) :-
    Expr \== expr([], [factor([I1], 1)]),
    multiply_item(Is1, I1, Done, Is).

:- pop_prolog_flag(multi_arity_warnings).

%
%  Divide two normal-form expressions.
%
divide_expr(_,   bot, bot).
divide_expr(bot, A2,  bot) :-
    A2 \== bot.
divide_expr(A1, inf, Zero) :-
    A1 \== bot,
    normal_form(0, Zero).
divide_expr(inf, A2, inf) :-
    A2 \== bot,
    A2 \== inf.
divide_expr(E1, E2, E) :-
    general_form(E2, E3),
    ( number(E3) ->
        ( X is 1/E3,
            normal_form(X, E4) ) ;
        ( Minus1 is -1,
            normal_form(Minus1, MinusOne),
            exp_expr(E2, MinusOne, E4) ) ),
    multiply_expr(E1, E4, E).

:- pred exp_expr(E1, E2, E)
   %% : ( normal_form_expression(E1), normal_form_expression(E2), var(E) )
   %% => ( normal_form_expression(E1), normal_form_expression(E2),
   %%      normal_form_expression(E) )
   + ( not_fails, is_det, covered )
   # "Compute the exponent in normal-form.".

exp_expr(_, bot, bot) :- !.
exp_expr(bot, _, bot) :- !.
exp_expr(_, inf, inf) :- !.
exp_expr(inf, _, inf) :- !.
% 0**0 = bot
exp_expr(expr([], []), expr([], []), bot) :- !.
% X**0 = 1
exp_expr(_, expr([], []), expr([], [factor([], 1)])) :- !.
% X**1 = X
exp_expr(E1, expr([], [factor([], I)]), E1) :- I =:= 1, !.
% 0**X = 0
exp_expr(expr([], []), _, expr([], [])) :- !.
% 1**X = 1
exp_expr(expr([], [factor([], I)]), _, expr([], [factor([], 1)])) :- I =:= 1, !.
exp_expr(expr([], [factor([], I1)]), expr([], [factor([], I2)]),
         expr([], [factor([], E)])) :- !,
    pow(I1, I2, E).
% X ** (A*log(X,Y)) = Y**A
exp_expr(A, expr([], [factor(Factors0, C)]), Res) :-
    member(log(A,B), Factors0), !,
    ord_delete(Factors0, log(A,B), Factors1),
    exp_expr(B, expr([], [factor(Factors1, C)]), Res).
% (A*B)**X = A**X * B**X
exp_expr(expr([], [factor(Factors0, C)]), B, expr([], [factor(Factors1, D)])) :-
    ( C =\= 1 ; Factors0 \= [_] ), !,
    exp_factors(Factors0, C, B, Factors1, D).
% (X**Y)**Z = X**(Y*Z)
exp_expr(expr([], [factor([exp(X,Y)], _One)]), B, Res) :- !,
    multiply_expr(Y, B, C),
    exp_expr(X, C, Res).
exp_expr(expr([], [factor([$(e)], 1)]), expr([], [factor([], I2)]),
         expr([], [factor([], E)])) :-
    exp(I2, E).
exp_expr(E1, E2, expr([], [factor([exp(E1, E2)], 1)])).

exp_factors(Factors0, C, expr([], [factor([], N)]), Factors1, D) :- !,
    pow(C, N, D),
    maplist(exp_term(expr([], [factor([], N)])), Factors0, Factors1).
exp_factors(Factors0, C, B, Factors2, 1) :-
    ( C =:= 1 ->
        Factors2 = Factors1
    ;
        Factors2 = [exp(expr([], [factor([], C)]),B)|Factors1] ),
    maplist(exp_term(B), Factors0, Factors1).

exp_term(Exp, Base, Res) :-
    exp_expr(expr([], [factor([Base],1)]), Exp, expr([], [factor([Res], _)])).

%
%  compute the logarithm in normal-form.
%

log_expr(_, bot, bot) :- !.
log_expr(bot, _, bot) :- !.
log_expr(_, inf, inf) :- !.
log_expr(inf, _, bot) :- !.
% log(1, X) = inf
log_expr(expr([], [factor([], One)]), _, inf) :- One =:= 1, !.
% log(0, 0) = bot
log_expr(expr([], []), expr([], []), bot) :- !.
% log(x,x) = 1
log_expr(E1, E1, expr([], [factor([], 1)])) :- !.
% log(x,1) = 0
log_expr(_, expr([], [factor([], I)]), expr([], [])) :- I =:= 1, !.
log_expr(expr([], [factor([], I1)]), expr([], [factor([], I2)]),
         expr([], [factor([], F)])) :-
    logar(I1, I2, F).
log_expr(expr([], [factor([$(e)], One)]), expr([], [factor([], I2)]),
         expr([], [factor([], F)])) :-
    One =:= 1, !,
    log(I2, F).
% log(x,x^y) = y
log_expr(A, expr([], [factor([exp(A,B)], One)]),B):- One =:= 1, !.
% log(x,(y_1*...*y_n)*k) = log(x, k) + sum_i log(x, y_i)
log_expr(A, expr([],[factor(Factors0,K)]), B) :-
    ( Factors0 = [_,_|_]
    ; K =\= 1
    ), !,
    normal_form(K, NK),
    log_expr(A, NK, Ini),
    maplist(log_simpl_each(A), Factors0, Factors),
    foldl(add_expr, Factors, Ini, B).
log_expr(E1, E2, expr([], [factor([log(E1, E2)], 1)])).

log_simpl_each(A, Factor0, Factor) :-
    log_expr(A, expr([],[factor([Factor0],1)]), Factor).

%
%  compute the factorial of a normal-form expression.
%
factorial_expr(bot, bot) :- !.
factorial_expr(inf, inf) :- !.
factorial_expr(expr([], []),   expr([], [factor([], 1)])) :- !.
factorial_expr(expr([], [factor([], I)]), expr([], [factor([], F)])) :-
    ( float(I) ->
        I1 is integer(I),
        I1 =:= I
    ;
        I1 = I ),
    nnegint(I1), !,
    factorial(I1, F).
factorial_expr(E, expr([], [factor([fact(E)], 1)])).

%
%  Absolute value of a normal-form expression (from branch 290 by Victor
%  Perez). The absolute value of a single monomial is the product of the
%  absolute values of its coefficient and items; any other expression E
%  becomes the item abs(E).
%
abs_expr(bot, bot) :- !.
abs_expr(inf, inf) :- !.
abs_expr(expr([], []), expr([], [])) :- !.
abs_expr(expr([], [factor([$(e)], I)]), expr([], [factor([$(e)], A)])) :- !,
    A is abs(I).
abs_expr(expr([], [factor(Factors0, C)]), expr([], [factor(Factors1, A)])) :-
    ( C < 0 ; Factors0 \= [_] ), !,
    maplist(abs_factor, Factors0, Factors1),
    A is abs(C).
abs_expr(expr([], [factor([], I)]), expr([], [factor([], A)])) :- !,
    A is abs(I).
abs_expr(expr([], [factor([exp(E1, E2)], I)]),
         expr([], [factor([exp(A1, E2)], A)])) :- !,
    abs_expr(E1, A1),
    A is abs(I).
abs_expr(expr([], [factor([abs(E)], I)]), expr([], [factor([abs(E)], A)])) :- !,
    A is abs(I).
abs_expr(E, expr([], [factor([abs(E)], 1)])).

abs_factor(Factor0, Factor1) :-
    abs_expr(expr([], [factor([Factor0], 1)]),
             expr([], [factor([Factor1], _)])).
