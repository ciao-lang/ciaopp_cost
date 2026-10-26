:- module(diff_equ_res, [solve_diff_equ/7, solve_diff_equ/8, diff_equ_type/7],
    [assertions]).

:- doc(author, "Edison Mera").
:- doc(author, "Pedro L@'{o}pez (lower bounds, CiaoPP integration, fixes in 2026)").
:- doc(author, "Francisco Bueno (CiaoPP integration)").

%
%  This file contains the procedures for solving linear difference equations.
%

:- use_module(resources(diff_equation_res/first_order_res), 
        [
            first_order_diff_equ/6,
            solve_fode/5
        ]).
:- use_module(resources(diff_equation_res/second_order_res), 
        [
            second_order_diff_equ/6,
            solve_sode/6
        ]).
:- use_module(resources(diff_equation_res/higher_order_res), 
        [
            higher_order_diff_equ/6,
            solve_hode/5
        ]).
:- use_module(resources(diff_equation_res/divide_conquer_res), 
        [
            divide_conquer_diff_equ/6,
            divide_conquer_diff_equ_difference_1/6,
            solve_dcde/6,
            solve_dcde_diff_1/6
        ]).
:- use_module(resources(diff_equation_res/mutual_size_res), 
        [
            mutual_size_diff_equ/6,
            solve_msde/5
        ]).
:- use_module(resources(diff_equation_res/diff_equ_implicit_size_res), 
        [
            implicit_size_diff_equ/6,
            solve_isde/4
        ]).
:- use_module(resources(diff_equation_res/explicit_size_res), 
        [
            explicit_size_diff_equ/6,
            solve_esde/4
        ]).
:- use_module(resources(diff_equation_res/list_size_res), 
        [
            list_size_diff_equ/6,
            solve_lsde/4
        ]).

:- use_module(library(messages), [debug_message/1,debug_message/2]).
:- use_module(resources(algebraic_res/general_form_res),[general_form/2]).
:- use_module(resources(algebraic_res/normal_form_res),[normal_form/2]).

% TODO: See if it is possible to generalize the type
% divide_conquer_diff_1. Check the correctness of its
% solution.

%% %% PBC: not used now
%% % Added by PLG (25-Mar-97)
%%      write_equs_general_form( [] ).
%% write_equs_general_form( [ equ( A, B, E ) |Eqs ] ) :-
%%      general_form( E, GE ), nl, write( A ), write( ' ' ), write( B ),
%%      write( ' ' ), write( GE ), nl,
%%      write_equs_general_form( Eqs ).

%
%  Determine the type of a difference equation.
%
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, first_order) :-
    first_order_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of first order").
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, second_order) :-
    second_order_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    general_form(Equ,GEqu),
    debug_message("Recurrence equation of second order >>> ~q",[GEqu]).
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, higher_order) :-
    higher_order_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of higher order").
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, divide_conquer) :-
    divide_conquer_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of divide and conquer").
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, divide_conquer_diff_1) :-
    divide_conquer_diff_equ_difference_1(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of divide and conquer (diff 1)").
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, mutual_size) :-
    mutual_size_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of mutual size").
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, implicit_size) :-
    implicit_size_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of implicite size").
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, explicit_size) :-
    explicit_size_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of explicit size").
diff_equ_type(Equ, Var, Pred, A1n, A2n, Bn, list_size) :-
    list_size_diff_equ(Equ, Var, Pred, A1n, A2n, Bn), !,
    debug_message("Recurrence equation of list  size").
diff_equ_type(_, _, _, _, _, _, no_match).

:- push_prolog_flag(multi_arity_warnings, off).

% solve_diff_equ(Type,Bound,Var,A1n,A2n,Bn,Ivalue,Sol)
% Solve a difference equation for the bound Bound (upper or lower).
% The solvers of the equations on the size of a term (implicit_size,
% explicit_size and list_size) give upper bounds, so their equations
% are solved apart for lower bounds. The other solvers give the same
% solution for both bounds, except when they cannot solve the equation.
solve_diff_equ(Type, Bound, Var, _, _, Bn, Ivalue, Sol) :-
    Bound == lower,
    term_size_diff_equ_type(Type),
    !,
    lower_term_size_diff_equ(Type, Var, Bn, Ivalue, Sol).
solve_diff_equ(Type, Bound, Var, A1n, A2n, Bn, Ivalue, Sol) :-
    solve_diff_equ(Type, Var, A1n, A2n, Bn, Ivalue, Sol0),
    % The solvers return inf when they cannot solve the equation, which
    % is not a lower bound.
    ( Bound == lower, Sol0 == inf ->
        normal_form(0, Sol)
    ; Sol = Sol0
    ).

term_size_diff_equ_type(implicit_size).
term_size_diff_equ_type(explicit_size).
term_size_diff_equ_type(list_size).

% A lower bound for f(n) = f(n1) + ... + f(nk) + Bn, where n is the size
% of a term (its number of nodes) and n1,...,nk the sizes of some of its
% arguments, with f(1) = Ival. If the recursion is on all the arguments
% (implicit_size and list_size), each node of the term contributes with
% Ival (the nodes of size 1) or with Bn (the other nodes), so for
% constant Bn the solution is not below min(Bn,Ival)*n. In any other
% case the lower bound is 0.
lower_term_size_diff_equ(Type, Var, Bn, Ivalue, Sol) :-
    Type \== explicit_size,
    normal_form(1, One),
    Ivalue = [val(Iindex, Ival)],
    Iindex == One,
    general_form(Ival, GIval),
    number(GIval),
    constant_factors(Bn, C),
    Min is min(C, GIval),
    Min > 0,
    !,
    normal_form(Min*Var, Sol).
lower_term_size_diff_equ(_, _, _, _, Sol) :-
    normal_form(0, Sol).

constant_factors([], 0).
constant_factors([factor([], C)], C).

% solve_diff_equ(first_order,Var,An,_,Bn,Ivalue,Sol)
% Solve a difference equation.
% Ivalue is a list
% PLG
solve_diff_equ(first_order, Var, An, _, Bn, Ivalue, Sol) :-
    solve_fode(Var, Ivalue, An, Bn, Sol).
solve_diff_equ(second_order, Var, A1n, A2n, Bn, Ivalue, Sol) :-
    solve_sode(Var, Ivalue, A1n, A2n, Bn, Sol).
solve_diff_equ(higher_order, Var, A1n, _, Bn, Ivalue, Sol) :-
    solve_hode(Var, Ivalue, A1n, Bn, Sol).
solve_diff_equ(divide_conquer, Var, A1n, A2n, Bn, Ivalue, Sol) :-
    solve_dcde(Var, Ivalue, A1n, A2n, Bn, Sol).
solve_diff_equ(divide_conquer_diff_1, Var, A1n, A2n, Bn, Ivalue, Sol) :-
    solve_dcde_diff_1(Var, Ivalue, A1n, A2n, Bn, Sol).
solve_diff_equ(mutual_size, Var, An, _, Bn, Ivalue, Sol) :-
    solve_msde(Var, Ivalue, An, Bn, Sol).
solve_diff_equ(implicit_size, Var, _, _, Bn, Ivalue, Sol) :-
    solve_isde(Var, Ivalue, Bn, Sol).
solve_diff_equ(explicit_size, Var, _, _, Bn, Ivalue, Sol) :-
    solve_esde(Var, Ivalue, Bn, Sol).
solve_diff_equ(list_size, Var, _, _, Bn, Ivalue, Sol) :-
    solve_lsde(Var, Ivalue, Bn, Sol).

:- pop_prolog_flag(multi_arity_warnings).
% Commented out PLG
% solve_diff_equ(no_match,_,_,_,inf).
% Added by PLG

% :- push_prolog_flag(multi_arity_warnings, off).

% :- use_module(resources(resources_basic), [bound_bottom/2]).

% solve_diff_equ(no_match, Bound, _, _, _, Sol) :-
%       bound_bottom(Bound, Sol0),
%       normal_form(Sol0, Sol).

% :- pop_prolog_flag(multi_arity_warnings).

%End added.
