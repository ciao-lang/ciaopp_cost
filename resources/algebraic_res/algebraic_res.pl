:- module(algebraic_res, [], [assertions]).

:- doc(author, "Edison Mera").

%
%  This file contains the procedures for performing algebraic computations
%  in normal-form.
%

:- reexport(resources(algebraic_res/algebraic__res),
        [
            add_expr/3,
            divide_expr/3,
            exp_expr/3,
            factorial_expr/2,
            log_expr/3,
            multiply_expr/3,
            subtract_expr/3
        ]).
:- reexport(resources(algebraic_res/arithm_opers_res),
        [
            pow/3,
            logar/3,
            factorial/2
        ]).
:- reexport(resources(algebraic_res/compare_res),
        [
            exp_greater_eq_than/2,
            exp_greater_than/2,
            exp_eq_than/2,
            order_of_function/2,
            complexity_order_greater_than/2,
            complexity_order_greater_eq_than/2
        ]).
:- reexport(resources(algebraic_res/general_form_res),
        [
            general_form/2,
            time_general_form/2
        ]).
:- reexport(resources(algebraic_res/maxmin_res),
        [
            max_expr/3
        ]).
:- reexport(resources(algebraic_res/normal_form_res),
        [
            time_normal_form/2,
            normal_form/2
        ]).
:- reexport(resources(algebraic_res/simpl_form_res),
        [
            list_simplification/2,
            simplification/2
        ]).
:- reexport(resources(algebraic_res/normal_form_basic_res),
        [
            userfunc/1,
            variable/1
        ]).
:- reexport(resources(algebraic_res/sumprod_res),
        [
            prod_expr/5,
            sum_expr/5
        ]).
