:- module(simpl_form_res,
          [simplification/2, list_simplification/2], [assertions, nativeprops]).

:- doc(author, "Edison Mera").

%! \title Simplify Form Resources
%
% Predicates to simplify general form expresssion.
%

:- use_module(resources(algebraic_res/general_form_res), [general_form/2]).
:- use_module(resources(algebraic_res/normal_form_res), [normal_form/2]).

:- pred simplification(X, Y)
   : ( list(X), var(Y) )
   => ( list(X), list(Y) )
   + ( not_fails, is_det, covered )
   # "Simplifies a list of terms.".

list_simplification([],     []).
list_simplification([X|Xs], [Y|Ys]) :-
    simplification(X, Y),
    list_simplification(Xs, Ys).

:- pred simplification(X, Y)
   : ( gnd(X), var(Y) )
   => ( gnd(X), gnd(Y) )
   + ( not_fails, is_det, covered )
   # "Simplifies a general form expression.".

:- pred simplification(X, Y)
   : ( nonground(X), var(Y) )
   => ( nonground(X), Y = bot )
   + ( not_fails, is_det, covered )
   # "nonground terms are simplified to bottom.".

simplification(X, bot) :- nonground(X), !.
simplification(X, Y) :-
    normal_form(X, Z),
    general_form(Z, Y).
