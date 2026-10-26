:- module(_, [
    dot_product/3,
    increment_vector/3,
    max_element/2,
    min_element/2,
    scalar_multiplication/3,
    scalar_multiplication_expr/3,
    summation/2,
    vector_addition/3
], [assertions, regtypes, resources(inferres_decl)]).

:- doc(author, "V@'{i}ctor P@'{e}rez").

%! \title Vectors Resources
%
% Provides predicates to perform arithmetic operations over a
% collection of terms.
%

:- use_module(library(hiordlib), [foldl/4, foldl/5, maplist/3, maplist/4]).

:- use_module(resources(algebraic_res/algebraic__res),
              [add_expr/3, multiply_expr/3]).
:- use_module(resources(algebraic_res/normal_form_basic_res),
              [normal_form_expression/1]).
:- use_module(resources(algebraic_res/simpl_form_res), [simplification/2]).

% ------------------------------------------------------------------------
%! # Addition
%
%! ## Normal Form
%

:- pred increment_vector(A, B, C)
   : ( list(normal_form_expression, A), normal_form_expression(B), var(C) )
   => ( list(normal_form_expression, A), normal_form_expression(B),
        list(normal_form_expression, C) )
   + ( not_fails, is_det, covered )
   # "Increments each value in a normal form vector by a given factor.".

increment_vector(A, B, C) :-
    maplist(add_expr(B), A, C).

%! ## General Form
%

:- pred vector_addition(A,B,C)
   : ( list(A), list(B), var(C) )
   => ( list(A), list(B), list(C) )
   + ( not_fails, is_det )
   # "Adds two vectors.".

vector_addition(A, B, C) :- maplist(add, A, B, C).

:- pred summation(V,S)
   : ( list(V), var(S) )
   => ( list(V), gnd(S) )
   + ( not_fails, is_det, covered )
   # "Performs the sumation of a list of elements".

summation(V, S) :-
    foldl(build_summation, V, 0, Sum),
    simplification(Sum, S).

build_summation(A, B, A+B).

add(A, B, S) :-
    simplification(A + B, S).

% ------------------------------------------------------------------------
%! # Multiplication
%
%! ## Normal Form
%

:- pred scalar_multiplication_expr(X, F, Y)
   : ( list(normal_form_expression, X), normal_form_expression(F), var(Y) )
   => ( list(normal_form_expression, X), normal_form_expression(F),
        list(normal_form_expression, Y) )
   + ( not_fails, is_det, covered )
   # "Performs the scalar multiplication of a vector and a scalar in normal form.".

scalar_multiplication_expr(X, F, Y) :-
    maplist(multiply_expr(F), X, Y).

%! ## General Form
%

:- pred scalar_multiplication(X, K, Y)
   : ( list(X), term(K), var(Y) )
   => ( list(X), term(K), gnd(Y) )
   + ( not_fails, is_det, covered )
   # "Performs the scalar multiplication of a vector and a scalar.".

scalar_multiplication(X, K, Y) :- maplist(product(K), X, Y).

:- pred dot_product(A, B, C)
   : ( list(A), list(B), var(C) )
   => ( list(A), list(B), gnd(C) )
   + ( not_fails, is_det )
   # "Performs the dot product of two vectors.".

dot_product(A, B, C) :-
    foldl(build_dot_product, A, B, 0, Prod),
    simplification(Prod, C).

build_dot_product(A, B, X, A*B+X).

product(K, X, Y) :-
    simplification(K * X, Y).

% ------------------------------------------------------------------------
%! # Maximum

:- pred max_element(X, Max)
   : ( list(X), var(Max) )
   => ( list(X), gnd(Max) )
   + ( not_fails, is_det, covered )
   # "Obtains the maximum expression of a vector".

max_element(X, Max) :-
    foldl(max_, X, 0, Max).

max_(X, Y, Max) :-
    simplification(max(X,Y), Max).

% ------------------------------------------------------------------------
%! # Minimum

:- pred min_element(X, Min)
   : ( list(X), var(Min) )
   => ( list(X), gnd(Min) )
   + ( not_fails, is_det, covered )
   # "Obtains the minimum expression of a vector".

min_element(X, Min) :-
    foldl(min_, X, inf, Min).

min_(X, Y, Min) :-
    simplification(min(X,Y), Min).
