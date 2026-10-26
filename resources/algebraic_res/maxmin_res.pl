:- module(maxmin_res, [
    max/3,
    max_expr/3,
    max_term_by_term/3, %% Added by JNL (it could be temporary)
    maximum/3,
    min_expr/3,
    min/3,
    minimum/3,
    negative_expr/1, %% Added by JNL (it could be temporary)
    positive_expr/1 %% Added by JNL (it could be temporary)
], [assertions, resources(inferres_decl)]).

:- doc(author, "Pedro L@'{o}pez (CiaoPP integration, fixes in 2026)").
:- doc(author, "Edison Mera (resources version)").

%
%  This file contains the procedures for performing maximum and minimum
%  functions in normal-form.
%

:- use_module(resources(algebraic_res/normal_form_res), 
        [normal_form/2]).
:- use_module(resources(algebraic_res/normal_form_basic_res), [
    max_expression/1,
    min_expression/1,
    normal_form_expression/1,
    number_lattice_neginf/1,
    variable/1,
    userfunc/1
]).
:- use_module(resources(algebraic_res/algebraic__res), 
        [
            multiply_expr/3,
            add_expr/3,
            add_factors/3,
            add_terms/3,
            subtract_expr/3,
            divide_expr/3,
            abs_expr/2
        ]).
:- use_module(resources(top_res/utility_res), [nonnumber/1, noninteger/1]).

:- pred max_expr(E1, E2, E)
   : ( normal_form_expression(E1), normal_form_expression(E2), var(E) )
   => ( normal_form_expression(E1), normal_form_expression(E2),
        normal_form_expression(E) )
   + ( not_fails, is_det, covered )
   # "Perform the maximum function in normal-form.".

max_expr(_, bot, bot) :- !.
max_expr(bot, _, bot) :- !.
max_expr(_, inf, inf) :- !.
max_expr(inf, _, inf) :- !.
max_expr(E1, E2, E) :-
    Minus1 is -1,
    normal_form(Minus1, Y1),
    multiply_expr(Y1, E2, Y2),
    add_expr(E1, Y2, Y),
    max_sign_expr(E1, E2, Y, E).

%
%  Determine the maximum based on the sign of the difference.
%
max_sign_expr(E1, _, Y, E1) :-
    positive_expr(Y),
    !.
max_sign_expr(_, E2, Y, E2) :-
    negative_expr(Y),
    !.
max_sign_expr(E1, E2, Y, E) :-
    (
        (positive_expr(Y) ; negative_expr(Y)) ->
        fail
    ;
        max_term_by_term(E1, E2, E)
    ).

:- pred min_expr(E1, E2, E)
   : ( normal_form_expression(E1), normal_form_expression(E2), var(E) )
   => ( normal_form_expression(E1), normal_form_expression(E2),
        normal_form_expression(E) )
   + ( not_fails, is_det, covered )
   # "Perform the minimum function in normal-form.".

min_expr(_, bot, bot) :- !.
min_expr(bot, _, bot) :- !.
min_expr(E1, inf, E1) :- !.
min_expr(inf, E2, E2) :- !.
min_expr(E1, E2, E) :-
    Minus1 is -1,
    normal_form(Minus1, Y1),
    multiply_expr(Y1, E2, Y2),
    add_expr(E1, Y2, Y),
    min_sign_expr(E1, E2, Y, E).

%
%  Determine the minimum based on the sign of the difference.
%
min_sign_expr(E1, _, Y, E1) :-
    negative_expr(Y),
    !.
min_sign_expr(_, E2, Y, E2) :-
    positive_expr(Y),
    !.
% When the sign of E1-E2 is unknown, the minimum is
% (E1+E2-abs(E1-E2))/2 (from branch 290 by Victor Perez). Choosing one
% of the operands (as before, the one of smaller ground size) is not a
% lower bound when the other one is smaller.
min_sign_expr(E1, E2, _Y, E) :-
    add_expr(E1, E2, Sum),
    subtract_expr(E1, E2, Diff),
    abs_expr(Diff, Abs),
    subtract_expr(Sum, Abs, DoubleE),
    normal_form(2, Two),
    divide_expr(DoubleE, Two, E).

%
%  Test if a normal-form expression is positive.
%
positive_expr(expr(T, F)) :-
    positive_terms(T),
    positive_factors(F).

%
%  Test if the normal-form terms are positive.
%
positive_terms([]).
positive_terms([term(_, F)|Ts]) :-
    positive_factors(F),
    positive_terms(Ts).

%
%  Test if the normal-form factors are positive.
%
positive_factors([]).
positive_factors([F|Fs]) :-
    positive_factor(F),
    positive_factors(Fs).

positive_factor(factor(I, C)) :-
    pos_factor(I, C).

pos_factor([], C) :-
    C > 0.
pos_factor([I|Is], C) :-
    positive_item(I),
    pos_factor(Is, C).

%
%  Test if a normal-form item is positive.
%
% A power with a constant exponent is positive if its base is positive
% or the exponent is an even integer (e.g., (X-5)**3 is negative for
% X < 5).
positive_item(V) :- variable(V), !.
positive_item(abs(_)) :- !.
positive_item(exp(Base, expr([], [factor([], C)]))) :-
    ( positive_expr(Base) -> true ; even_integer(C) ),
    !.
positive_item(exp(expr([], [factor([], C)]), _)) :-
    C > 0.

even_integer(C) :-
    I is integer(C),
    I =:= C,
    I mod 2 =:= 0.

%
%  Test if a normal-form expression is negative.
%
negative_expr(expr(T, F)) :-
    negative_terms(T),
    negative_factors(F).

%
%  Test if the normal-form terms are negative.
%
negative_terms([]).
negative_terms([term(_, F)|Ts]) :-
    negative_factors(F),
    negative_terms(Ts).

%
%  Test if the normal-form factors are negative.
%
negative_factors([]).
negative_factors([F|Fs]) :-
    negative_factor(F),
    negative_factors(Fs).

negative_factor(factor(I, C)) :-
    neg_factor(I, C).

neg_factor([], C) :-
    C < 0.
neg_factor([I|Is], C) :-
    positive_item(I),
    neg_factor(Is, C).

%
%  Determine the maximum of two expressions term by term.
%
max_term_by_term(expr(T1, F1), expr(T2, F2), expr(T, F)) :-
%nl,
%write(T1),nl,
%write(T2),nl,
    max_terms(T1, T2, T),
%write(T),nl,
    max_factors(F1, F2, F).

:- push_prolog_flag(multi_arity_warnings, off).

%
max_terms([term([P1], C1)], [term([P2], C2)], Term) :-
    userfunc(P1), functor(P1, F, N),
    userfunc(P2), functor(P2, F, N),
    arg(1, P1, A), arg(1, P2, A),
    !,
    max_terms(N, P1, P2, C1, C2, Term).
max_terms(T1, T2, T) :-
    add_terms(T1, T2, T).

%
max_terms(_, P1, P2, C1, C2, [term([P1], C)]) :-
    P1 == P2,
    !,
    max_factors(C1, C2, C).
max_terms(Arity, P1, P2, C1, C2, [term([P1], C1)]) :-
    P1 \== P2,
    larger_terms(3, Arity, P1, P2),
    larger_factors(C1, C2),
    !.
max_terms(Arity, P1, P2, C1, C2, [term([P2], C2)]) :-
    P1 \== P2,
    larger_terms(3, Arity, P2, P1),
    larger_factors(C2, C1),
    !.
max_terms(_, P1, P2, C1, C2, T) :-
    P1 \== P2,
    add_terms([term([P1], C1)], [term([P2], C2)], T).

:- pop_prolog_flag(multi_arity_warnings).

%
larger_terms(I, Arity, _, _) :-
    I > Arity,
    !.
larger_terms(I, Arity, P1, P2) :-
    I =< Arity,
    arg(Arity, P1, Arg1),
    arg(Arity, P2, Arg2),
    normal_form(-1, Minus1),
    multiply_expr(Minus1, Arg2, MArg2),
    add_expr(Arg1, MArg2, Arg),
    positive_expr(Arg),
    Arity1 is Arity -1,
    larger_terms(I, Arity1, P1, P2).

%
larger_factors(F1, F2) :-
    normal_form(-1, Minus1),
    multiply_expr(Minus1, expr([], F2), E2),
    add_expr(expr([], F1), E2, E),
    positive_expr(E).

%
max_factors(F1, F2, F) :-
    add_factors(F1, F2, F).

% ------------------------------------------------------------------------
%! # General Form Arithmetics
%

:- pred maximum(N, M, S)
   : ( number_lattice_neginf(N), number_lattice_neginf(N), var(S) )
   => ( number_lattice_neginf(N), number_lattice_neginf(N),
        number_lattice_neginf(S) )
   + ( not_fails, is_det, covered )
   # "Performing the maximum function with top, bottom, infinite and negative infinite.".

:- pred maximum(N, M, S)
   : var(S)
   => max_expression(S)
   # "Performing the symbolic maximum function.".

maximum(_, top, top) :- !.
maximum(top, _, top) :- !.
maximum(N, bot, N) :- !.
maximum(bot, M, M) :- !.
maximum(_, inf, inf) :- !.
maximum(inf, _, inf) :- !.
maximum(N, neginf, N) :- !.
maximum(neginf, M, M) :- !.
maximum(N, N, N) :- !.
maximum(N, M, S) :- number(N), number(M), !,
    max(N, M, S).
maximum(N, M, max(N, M)).

:- pred max(A, B, C)
   : ( number(A), number(B), var(C) )
   => ( number(A), number(B), number(C) )
   + ( not_fails, is_det, covered )
   # "Calculates the maximum of two numbers.".

max(A, B, A) :- A > B, !.
max(_, B, B).

:- pred minimum(N, M, S)
   : ( number_lattice_neginf(N), number_lattice_neginf(N), var(S) )
   => ( number_lattice_neginf(N), number_lattice_neginf(N),
        number_lattice_neginf(S) )
   + ( not_fails, is_det, covered )
   # "Performing the minimum function with top, bottom, infinite and negative infinite.".

:- pred minimum(N, M, S)
   : var(S)
   => min_expression(S)
   # "Performing the symbolic minimum function.".

minimum(_, top, top) :- !.
minimum(top, _, top) :- !.
minimum(N, bot, N) :- !.
minimum(bot, M, M) :- !.
minimum(N, inf, N) :- !.
minimum(inf, M, M) :- !.
minimum(_, neginf, neginf) :- !.
minimum(neginf, _, neginf) :- !.
minimum(N, N, N) :- !.
minimum(N, M, S) :- number(N), number(M), !,
    min(N, M, S).
minimum(N, M, min(N, M)).

:- pred min(A, B, C)
   : ( number(A), number(B), var(C) )
   => ( number(A), number(B), number(C) )
   + ( not_fails, is_det, covered )
   # "Calculates the minimum of two numbers.".

min(A, B, A) :- A < B, !.
min(_, B, B).
