:- module(normal_form_res, [normal_form/2, time_normal_form/2],
          [assertions, nativeprops]).

:- doc(author, "Pedro L@'{o}pez (CiaoPP integration)").
:- doc(author, "Edison Mera (adaptation to resources)").

%
%  This file contains the procedures for transforming general-form 
%  expressions into normal-form expressions, and performing algebraic
%  simplification.
%

:- use_module(resources(top_res/utility_res), [compound/1]).
:- use_module(resources(algebraic_res/normal_form_basic_res), 
        [variable/1, userfunc/1]).
:- use_module(resources(algebraic_res/algebraic__res), 
        [
            add_expr/3,
            subtract_expr/3,
            multiply_expr/3,
            divide_expr/3,
            exp_expr/3,
            log_expr/3,
            factorial_expr/2,
            abs_expr/2
        ]).
:- use_module(resources(algebraic_res/maxmin_res), [max_expr/3, min_expr/3]).
:- use_module(resources(algebraic_res/sumprod_res), 
        [sum/5, sum_expr/5, prod/5, prod_expr/5]).

%
%  Transform a general-form expression into a normal-form expression.
%

time_normal_form(X, Y) :- resource_normal_form(X, Y), !.
time_normal_form(X, Y) :- normal_form(X, Y).

resource_normal_form([],     []).
resource_normal_form([X|Xs], [Y|Ys]) :-
    normal_form(X, Y),
    resource_normal_form(Xs, Ys).

normal_form(top, top) :- !.
normal_form(bot, bot) :- !.
%normal_form( minus_inf, minus_inf ) :- !.
normal_form(inf, inf) :- !.
normal_form(X,   Y) :-
    number(X),
    !,
    number_normal_form(X, Y).
normal_form(X, Y) :- numeric_constant(X), !,
    var_normal_form(X, Y).
normal_form(X, Y) :-
    compound(X),
    comp_normal_form(X, Y).

%
%  Transform a general-form number into a normal-form number.
%
number_normal_form(X, expr([], [factor([], X)])) :-
    X =\= 0,
    !.
number_normal_form(X, expr([], [])) :-
    X =:= 0.

%
%  Transform a general-form compound expression into a normal-form compound 
%  expression.
%
comp_normal_form(X, Y) :- variable(X), !,
    var_normal_form(X, Y).
comp_normal_form(+X, Y) :- !,
    normal_form(X, Y).
comp_normal_form(-X, Y) :- !,
    normal_form(X * -1, Y).
comp_normal_form(++X, Y) :- !,
    normal_form(X + 1, Y).
comp_normal_form(--X, Y) :- !,
    normal_form(X - 1, Y).
comp_normal_form(X+Y, Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    add_expr(X1, Y1, Z).
comp_normal_form(X-Y, Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    subtract_expr(X1, Y1, Z).
comp_normal_form(X*Y, Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    multiply_expr(X1, Y1, Z).
% TODO: // /2
comp_normal_form(X/Y, Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    divide_expr(X1, Y1, Z).
% TODO: rem/2
% TODO: mod/2
comp_normal_form(abs(X), Y) :- !,
    normal_form(X, X1),
    abs_expr(X1, Y).
% TODO: sign/1
% TODO: float_integer_part/1
% TODO: float_fractional_part/1
% TODO: truncate/1
% TODO: integer/1
% TODO: float/1
% TODO: floor/1
% TODO: round/1
% TODO: ceiling/1
comp_normal_form(X ** Y, Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    exp_expr(X1, Y1, Z).
% TODO: >> /2
% TODO: << /2
% TODO: /\ /2
% TODO: \/ /2
% TODO: \ /1
% TODO: # /2
comp_normal_form(exp(X), Y) :- !,
    normal_form(e ** X, Y).
comp_normal_form(log(X, Y), Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    log_expr(X1, Y1, Z).
comp_normal_form(log(X), Y) :- !,
    normal_form(log(e, X), Y).
comp_normal_form(log2(X), Y) :- !,
    normal_form(log(2, X), Y).
comp_normal_form(log10(X), Y) :- !,
    normal_form(log(10, X), Y).
comp_normal_form(sqrt(X), Y) :- !,
    normal_form(X ** 0.5, Y).
% TODO: sin/1
% TODO: cos/1
% TODO: atan/1
% TODO: gcd/2
comp_normal_form(fact(X), Y) :- !,
    normal_form(X, X1),
    factorial_expr(X1, Y).
comp_normal_form(max(X, Y), Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    max_expr(X1, Y1, Z).
comp_normal_form(min(X, Y), Z) :- !,
    normal_form(X, X1),
    normal_form(Y, Y1),
    min_expr(X1, Y1, Z).
comp_normal_form(sum(Var,Lb,Ub,Exp), Y) :- !,
    sum_normal_form(Var, Lb, Ub, Exp, Y).
comp_normal_form(prod(Var,Lb,Ub,Exp), Y) :- !,
    prod_normal_form(Var, Lb, Ub, Exp, Y).
comp_normal_form(X, Y) :-
    % TODO: Not working as expected(?)
    functor(X, arg, 2),
    !,
    function_expr(X, Y).
comp_normal_form(X, Y) :-
    % TODO: Not working as expected(?)
    functor(X, arity, 1),
    !,
    function_expr(X, Y).
comp_normal_form(X, Y) :-
    functor(X, head, 1),
    !,
    function_expr(X, Y).
comp_normal_form(X, Y) :-
    functor(X, tail, 1),
    !,
    function_expr(X, Y).
comp_normal_form(exp(X, Y), Z) :- !,
    normal_form(X ** Y, Z).
comp_normal_form(X, Y) :-
    userfunc(X),
    userfunc_normal_form(X, Y).

%
%  Transform a general-form variable into a normal-form variable.
%
var_normal_form(X, expr([], [factor([X], 1)])).

sum_normal_form(Var, Lb, Ub, Exp, Res) :- int(Lb), int(Ub), !,
    sum(Var, Lb, Ub, Exp, Res).
sum_normal_form(Index, 1, arity(Var), arg(Var, Index), Y) :- !,
    normal_form(Var -1, Y).
sum_normal_form(Var, Lower, Upper, Expr, Y) :-
    normal_form(Lower, NLower),
    normal_form(Upper, NUpper),
    normal_form(Expr, NExpr),
    sum_expr(Var, NLower, NUpper, NExpr, Y).

prod_normal_form(Var, Lb, Ub, Exp, Y) :- int(Lb), int(Ub), !,
    prod(Var, Lb, Ub, Exp, Y).
prod_normal_form(Var, Lower, Upper, Expr, Y) :-
    normal_form(Lower, NLower),
    normal_form(Upper, NUpper),
    normal_form(Expr, NExpr),
    prod_expr(Var, NLower, NUpper, NExpr, Y).

%
%  Transform a general-form sum or prod function into a normal-form 
%  sum or product function.
%
function_expr(X, expr([], [factor([Y], 1)])) :-
    functor(X, F, N),
    functor(Y, F, N),
    function_normal_form(N, X, Y).

function_normal_form(0, _, _) :- !.
function_normal_form(N, X, Y) :-
    N > 0,
    arg(N, X, Arg),
    normal_form(Arg, NArg),
    arg(N, Y, NArg),
    N1 is N -1,
    function_normal_form(N1, X, Y).

%
%  Transform a general-form user-defined function into a normal-form 
%  user-defined function.
%
userfunc_normal_form(X, expr([term([Y], [factor([], 1)])], [])) :-
    functor(X, F, N),
    functor(Y, F, N),
    function_normal_form(N, X, Y).
