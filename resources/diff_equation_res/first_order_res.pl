:- module(first_order_res,
        [
            first_order_diff_equ/6,
            solve_fode/5,
            solve_fovde/5,
            solve_fode_two_vars/8,
            solve_fode_linear_general/10
        ], [assertions, resources(inferres_decl)]).

:- doc(author, "Pedro L@'{o}pez (CiaoPP integration)").
:- doc(author, "Edison Mera (resources version)").
:- doc(author, "V@'{i}ctor P@'{e}rez").

%
%  first_order.pl 
%
%    Handle first-order linear difference equation.
%

:- use_module(resources(algebraic_res/normal_form_res), [normal_form/2]).
:- use_module(resources(algebraic_res/normal_form_basic_res), 
        [userfunc/1]).
:- use_module(resources(algebraic_res/general_form_res), [general_form/2]).
:- use_module(resources(algebraic_res/algebraic__res), 
        [
            add_expr/3,
            subtract_expr/3,
            exp_expr/3,
            divide_expr/3,
            multiply_expr/3
        ]).
:- use_module(resources(size_res/normalize__res), [substitute/4]).
:- use_module(resources(diff_equation_res/diff_equ_utility_res), 
        [const_coeff_solvable/2]).
:- use_module(resources(algebraic_res/sumprod_res), 
        [prod_expr/5, sum_expr/5]).

%
%  Test if a difference equation is linear first-order.
%
first_order_diff_equ(Equ, Var, F/_, An, _, Bn) :-
    Equ = expr([term([Dvar], An)], Bn),
    userfunc(Dvar),
    functor(Dvar, F, 1),
    arg(1, Dvar, Arg),
    Arg = expr([], [factor([Var], 1), factor([], I)]),
    I =:= -1.

%
%  Test if a difference equation is linear first-order with constant 
%  coefficient.
%
first_order_con_diff_equ(Var, Ivalue, A, B, An, Bn) :-
    A = [factor([], _)], % A constant
    An = expr([], A),
    const_coeff_solvable(B, Var),
    Bn = expr([], B),
    Ivalue = [val(Iindex, _)],
    general_form(Iindex, Index),
    integer(Index).

%
%  Test if a difference equation is linear first-order with variable 
%  coefficient.
%
first_order_var_diff_equ(_, Ivalue, A, B, An, Bn) :-
    An = expr([], A),
    Bn = expr([], B),
    Ivalue = [val(Iindex, _)],
    general_form(Iindex, Index),
    integer(Index).

%
%  Solve a linear first-order difference equation.
%
solve_fode(Var, Ivalue, A, B, Sol) :-
    first_order_con_diff_equ(Var, Ivalue, A, B, An, Bn), !,
    solve_focde(Var, Ivalue, An, Bn, Sol).
solve_fode(Var, Ivalue, A, B, Sol) :-
    first_order_var_diff_equ(Var, Ivalue, A, B, An, Bn), !,
    solve_fovde(Var, Ivalue, An, Bn, Sol).
solve_fode(_, _, _, _, inf).

%
%  Solve a linear first-order constant coefficient difference equation.
%
solve_focde(Var, Ivalue, A, Bn, Sol) :-
    normal_form(1, A), !,
    solve_fovde(Var, Ivalue, A, Bn, Sol).
solve_focde(Var, Ivalue, A, Bn, Sol) :-
    Bn = expr([], BN),
    first_order_par_sol(BN, Var, A, Sol1),
    first_order_gen_sol(Var, Ivalue, A, Sol1, Sol).

%
%
first_order_par_sol([], _, _, Sol) :-
    normal_form(0, Sol).
first_order_par_sol([F|Fs], Var, A, Sol) :-
    first_order_par_sol1(F, Var, A, Sol1),
    first_order_par_sol(Fs, Var, A, Sols),
    add_expr(Sol1, Sols, Sol).

%
%
first_order_par_sol1(factor([], C), _, An, Sol) :-
    general_form(An, A),
    normal_form(C/(1 -A), Sol).
first_order_par_sol1(factor([Var], C), Var, An, Sol) :-
    general_form(An, A),
    normal_form((C/(1 -A)) *Var-(A*C) / exp(1 -A, 2), Sol).
first_order_par_sol1(factor([exp(E1, E2)], C), Var, An, Sol) :-
    normal_form(Var, E1),
    normal_form(2,   E2),
    general_form(An, A),
    normal_form((C/(1 -A)) * exp(Var, 2)-((2 *A*C) / exp(1 -A, 2
            )) *Var+
        (exp(A, 2) *C+A*C) / exp(1 -A, 3), Sol).
first_order_par_sol1(factor([exp(E1, E2)], C), Var, An, Sol) :-
    E1 = expr([], [factor([], D)]),
    normal_form(Var, E2),
    general_form(An, A),
    A =\= D,
    normal_form((C*D/(D-A)) * exp(D, Var), Sol).
first_order_par_sol1(factor([exp(E1, E2)], C), Var, An, Sol) :-
    E1 = expr([], [factor([], D)]),
    normal_form(Var, E2),
    general_form(An, A),
    A =:= D,
    normal_form(C*Var* exp(D, Var), Sol).

%
%
first_order_gen_sol(Var, Ivalue, An, PSol, Sol) :-
    Ivalue = [val(Iindex, Ival)],
    general_form(PSol,   PSol1),
    general_form(Iindex, Iindex1),
    substitute(PSol1, Var, Iindex1, PSol2),
    normal_form(PSol2, PSol3),
    subtract_expr(Ival, PSol3, N),
    exp_expr(An, Iindex, D),
    divide_expr(N, D, C),
    normal_form(Var, Var1),
    exp_expr(An, Var1, G1),
    multiply_expr(C, G1, G2),
    add_expr(G2, PSol, Sol).

%
%  Solve a linear first-order variable coefficient difference equation.
%
solve_fovde(Var, Ivalue, An, Bn, Sol) :-
    Ivalue = [val(Iindex, Ival)],
    substitute(An, Var, $(i), AN),
    substitute(Bn, Var, $(j), BN),
    normal_form(1, One),
    add_expr(Iindex, One, Lower1),
    normal_form(Var, Upper),
    prod_expr($(i), Lower1, Upper, AN, P1),
    multiply_expr(Ival, P1, S1),
    normal_form(($(j)) +1, Lower2),
    prod_expr($(i), Lower2, Upper, AN, P2),
    multiply_expr(BN, P2, P3),
    sum_expr($(j), Lower1, Upper, P3, S2),
    add_expr(S1, S2, Sol).

% ------------------------------------------------------------------------
%! # Linear Recurrence Relations
%
% ## Substitutions
%
% Performs the required substitutions to the variables in order to
% obtain the final cost equation.
%

:- use_module(resources(top_res/utility_res), [var_to_ground/2]).

:- pred substitute_x(X, Expr0, Expr1)
   : ( gnd(X), gnd(Expr0), var(Expr1) )
   => ( gnd(X), gnd(Expr0), gnd(Expr1) )
   + ( not_fails, is_det )
   # "Performs the required substitution for the variable `x` to
     obtain the final cost equation.".

substitute_x(X, Expr0, Expr1) :-
    substitute(Expr0, X, X - $(i), Expr1).

:- pred substitute_y(I, Delta, Factor, Y, Expr0, Expr1)
   : ( gnd(I), num(Delta), num(Factor), gnd(Y), gnd(Expr0), var(Expr1) )
   => ( gnd(I), num(Delta), num(Factor), gnd(Y), gnd(Expr0), gnd(Expr1) )
   + ( not_fails, is_det )
   # "Performs the required substitution for the variable `y` to
     obtain the final cost equation, given the required parameters.".

substitute_y(I, Delta, 1, Y, Expr0, Expr1) :- !,
    substitute(Expr0, Y, Delta*I + Y, Expr1).
substitute_y(I, Delta, Factor, Y, Expr0, Expr1) :-
    substitute(Expr0, Y,
               Delta*(exp(Factor,I) - 1)/(Factor - 1) + Y*exp(Factor,I),
               Expr1).

%! ## With two Variables
%
% Given:
%
%   f(0,y) = g(y)
%   f(x,y) = u*f(x-1, k*y+d) + h(x,y)
%
% We have that:
%
%   f(x,y) =
%     if k = 1:
%         u**x * g(d*x + y) + sum u**i * h(x - i, d*i + y) from i=0 to x-1
%     else:
%         u**x * g(d*(k**x - 1)/(k-1) + y*k**x) +
%             sum u**i * h(x - i, d*(k**i - 1)/(k-1) + y*k**i) from i=0 to x-1
%
% For the case in which h(x,y) = a*x + b*y + c, u = 1, k = 1, we have:
%
%   f(x,y) = g(d*x+y) + a*x*(x+1)/2 + b*x*(d*(x-1)/2 + y) + c*x
%

:- use_module(library(lists), [sublist/2]).

solve_fode_two_vars(Var1, Var2, [val(Y,NExpr)], Delta, Factor, [factor([], U)],
                    Bn, Sol) :-
    general_form(NExpr,Expr),
    ( Y == Var1 ->
        X = Var2
    ;
        X = Var1 ),
    substitute_y(X, Delta, Factor, Y, Expr, ExpG),
    solve_fode_two_vars_(X, Y, Delta, Factor, U, Bn, Bg),
    normal_form(exp(U,X) * ExpG + Bg, Sol).

solve_fode_two_vars_(_X, _Y, _Delta, _Factor, _U, [], 0) :- !.
solve_fode_two_vars_(X, Y, Delta, 1, 1, Bn,
                     A*X*(X+1)/2 + B*X*(Delta*(X-1)/2 + Y) + C*X) :-
    sublist(Bn, [factor([X],A),factor([Y],B),factor([],C)]),
    var_to_ground([A,B,C], 0).
solve_fode_two_vars_(X, Y, Delta, Factor, U, Bn,
                     sum($(i),0,X-1,exp(U, $(i)) * B)) :-
    general_form(expr([],Bn), B0),
    substitute_x(X, B0, B1),
    substitute_y($(i), Delta, Factor, Y, B1, B).

%! ## With n Variables
%
% Given:
%
%   f(0,Y,Z) = g(Y,Z)
%   f(x,Y,Z) = u*f(x-1, Y+D_0, Z*K+D_1) + h(x,Y,Z)
%
% We have that:
%
%   f(x,Y,Z) = u**x * g(D_0*x+Y, D_1*(K**x - 1)/(K-1) + Z*K**x) +
%     sum u**i * h(x - i, D_0*i + Y, D_1*(K**i - 1)/(K-1) + Z*K**i)
%       from i=0 to x-1
%

:- use_module(library(hiordlib), [foldl/5, foldl/6]).

solve_fode_linear_general(X, Y, Z, Delta_0, Delta_1, K, [factor([],U)], NH, NG,
                          Sol) :-
    general_form(expr([],NH), H0),
    general_form(NG, G0),
    substitute_x(X, H0, H1),
    foldl(substitute_y_in_formulae(X), Y, Delta_0, G0-H1, G1-H2),
    foldl(substitute_z_in_formulae(X), Z, Delta_1, K, G1-H2, G-H),
    normal_form(exp(U,X)*G + sum($(i), 0, X-1, exp(U,$(i)) * H), Sol).

substitute_y_in_formulae(X, Y, Delta, G0-H0, G1-H1) :-
    substitute_z_in_formulae(X, Y, Delta, 1, G0-H0, G1-H1).

substitute_z_in_formulae(X, Z, Delta, K, G0-H0, G1-H1) :-
    substitute_y(X, Delta, K, Z, G0, G1),
    substitute_y($(i), Delta, K, Z, H0, H1).
