:- module(general_form_res, [time_general_form/2, general_form/2],
          [assertions, regtypes, resources(inferres_decl)]).

:- doc(author, "Pedro L@'{o}pez (CiaoPP integration)").
:- doc(author, "Edison Mera (resources version)").

%
%  This file contains the procedures for transforming the normal-form
%  expressions into the general-form expressions.
%

:- use_module(resources(algebraic_res/normal_form_basic_res), 
              [variable/1, userfunc/1]).

%
%  Transform a normal-form expression into a general-form expression.
%

time_general_form(A, B) :- resource_general_form(A, B), !.
time_general_form(A, B) :- general_form(A, B).

resource_general_form([],     []).
resource_general_form([X|Xs], [Y|Ys]) :-
    general_form(X, Y),
    resource_general_form(Xs, Ys).

%general_form( minus_inf, minus_inf ).
general_form(top,        top).
general_form(bot,        bot).
general_form(inf,        inf).
general_form(expr(T, F), Y) :-
    terms_general_form(T, 0, Y1),
    factors_general_form(F, Y1, Y).

%
%  Transform the normal-form terms into a general-form expression.
%
terms_general_form([],              Y, Y).
terms_general_form([term(P, F)|Ts], X, Y) :-
    primaries_general_form(P, P1),
    factors_general_form(F, 0, F1),
    ( (integer(F1), F1 < 0) ->
        ( MF1 is -F1,
            multiply(MF1, P1, Y1),
            subtraction(X, Y1, Y2) ) ;
        ( multiply(F1, P1, Y1),
            addition(X, Y1, Y2) ) ),
    terms_general_form(Ts, Y2, Y).

%
%  Transform the normal-form factors into a general-form expression.
%
factors_general_form([],                Y, Y).
factors_general_form([factor(I, C)|Fs], X, Y) :-
    items_general_form(I, 1, I1),
    ( C > 0 ->
        ( multiply(C, I1, Y1),
            addition(X, Y1, Y2) ) ;
        ( MC is -C,
            multiply(MC, I1, Y1),
            subtraction(X, Y1, Y2) ) ),
    factors_general_form(Fs, Y2, Y).

%
%  Transform the normal-form primaries into a general-form expression.
%
primaries_general_form(P, Y) :-
    items_general_form(P, 1, Y).

%
%  Transform the normal-form items into a general-form expression.
%
items_general_form([],     Y, Y).
items_general_form([I|Is], X, Y) :-
    item_general_form(I, Y1),
    multiply(X, Y1, Y2),
    items_general_form(Is, Y2, Y).

%
%  Transform a normal-form primary or item into a general-form expression.
%
item_general_form(I, I) :-
    ( variable(I) ; numeric_constant(I) ),
    !.
item_general_form(exp(E1, E2), Exp) :-
    !,
    general_form(E1, G1),
    general_form(E2, G2),
    ( G1 == e ->
        Exp = exp(G2)
    ; G2 == 0.5 ->
        Exp = sqrt(G1)
    ; Exp = G1 ** G2
    ).
item_general_form(log(E1, E2), Exp) :-
    !,
    general_form(E1, G1),
    general_form(E2, G2),
    ( G1 == e ->
        Exp = log(G2)
    ; Exp = log(G1, G2) ).
item_general_form(fact(E), fact(G)) :-
    !,
    general_form(E, G).
item_general_form(abs(E), abs(G)) :-
    !,
    general_form(E, G).
item_general_form(I, Y) :-
    functor(I, sum, 4),
    functor(Y, sum, 4),
    !,
    function_general_form(4, I, Y).
item_general_form(I, Y) :-
    functor(I, prod, 4),
    functor(Y, prod, 4),
    !,
    function_general_form(4, I, Y).
item_general_form(I, Y) :-
    functor(I, arg, 2),
    functor(Y, arg, 2),
    !,
    function_general_form(2, I, Y).
item_general_form(I, Y) :-
    functor(I, arity, 1),
    functor(Y, arity, 1),
    !,
    function_general_form(1, I, Y).
item_general_form(I, Y) :-
    functor(I, head, 1),
    functor(Y, head, 1),
    !,
    function_general_form(1, I, Y).
item_general_form(I, Y) :-
    functor(I, tail, 1),
    functor(Y, tail, 1),
    !,
    function_general_form(1, I, Y).
item_general_form(I, Y) :-
    userfunc(I),
    functor(I, F, N),
    functor(Y, F, N),
    function_general_form(N, I, Y).

%
%  Transform a normal-form user-defined function into a general-form expression.
%
function_general_form(0, _, _) :- !.
function_general_form(N, I, Y) :-
    N > 0,
    arg(N, I, Arg),
    general_form(Arg, Arg1),
    arg(N, Y, Arg1),
    N1 is N -1,
    function_general_form(N1, I, Y).

% ------------------------------------------------------------------------
%! # General Form Arithmetics
%
% General form arithmetics code to perform the normal to general form
% transformation.
%

:- pred addition(A,B,C)
   : ( number_lattice(A), number_lattice(B), var(C) )
   =>( number_lattice(A), number_lattice(B), number_lattice(C) )
   + ( not_fails, is_det, covered )
   #"Performing the symbolic addition with bottom.".

:- pred addition(A,B,C)
   : ( gnd(A), gnd(B), var(C) )
   =>( gnd(A), gnd(B), gnd(C) )
   + ( not_fails, is_det, covered )
   #"Performing the symbolic addition with bottom.".

addition(bot, _, bot) :- !.
addition(_, bot, bot) :- !.
addition(inf, _, inf) :- !.
addition(_, inf, inf) :- !.
addition(A1, A2, A) :- number(A1), number(A2), !,
    A is A1+A2.
addition(A1, A2, A1) :- number(A2), A2 =:= 0, !.
addition(A1, A2, A2) :- number(A1), A1 =:= 0, !.
addition(A1, A2, A1+A2).

:- pred subtraction(A,B,C)
   : ( number_lattice(A), number_lattice(B), var(C) )
   =>( number_lattice(A), number_lattice(B), number_lattice(C) )
   + ( not_fails, is_det, covered )
   #"Performing the symbolic subtraction with bottom.".

:- pred subtraction(A,B,C)
   : ( gnd(A), gnd(B), var(C) )
   =>( gnd(A), gnd(B), gnd(C) )
   + ( not_fails, is_det, covered )
   #"Performing the symbolic subtraction with bottom.".

subtraction(bot, _, bot) :- !.
subtraction(_, bot, bot) :- !.
subtraction(A1, A2, A) :- number(A1), number(A2), !,
    A is A1-A2.
subtraction(A1, A2, A1) :- number(A2), A2 =:= 0, !.
subtraction(A1, A2, -A2) :- number(A1), A1 =:= 0, !.
subtraction(A1, A2, A1-A2).

:- pred multiply(A,B,C)
   : ( number_lattice(A), number_lattice(B), var(C) )
   =>( number_lattice(A), number_lattice(B), number_lattice(C) )
   + ( not_fails, is_det, covered )
   #"Performing the symbolic multiplication with bottom.".

:- pred multiply(A,B,C)
   : ( gnd(A), gnd(B), var(C) )
   =>( gnd(A), gnd(B), gnd(C) )
   + ( not_fails, is_det, covered )
   #"Performing the symbolic multiplication with bottom.".

multiply(bot, _, bot) :- !.
multiply(_, bot, bot) :- !.
multiply(inf, _, inf) :- !.
multiply(_, inf, inf) :- !.
multiply(A1, A2, A) :- number(A1), number(A2), !,
    A is A1*A2.
multiply(_, A2, 0) :- number(A2), A2 =:= 0, !.
multiply(A1, _, 0) :- number(A1), A1 =:= 0, !.
multiply(A1, A2, A1) :- number(A2), A2 =:= 1, !.
multiply(A1, A2, A2) :- number(A1), A1 =:= 1, !.
multiply(A1, A2, A1*A2).
