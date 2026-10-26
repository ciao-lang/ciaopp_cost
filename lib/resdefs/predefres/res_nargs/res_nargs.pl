:- package(res_nargs).
:- use_package(resdefs).

:- resource nargs.

% Set the cost of entering a predicate to that returned by f_nargs.
:- head_cost(ub, nargs, f_nargs).
:- head_cost(lb, nargs, f_nargs).

% Load into the cost analyzer the file containing the definition of f_nargs.
:- load_resource_module(predefres(res_nargs/res_nargs_res)).

:- literal_cost(ub, nargs, 0).
:- literal_cost(lb, nargs, 0).

:- trust_default + cost(ub, nargs, 0).
:- trust_default + cost(lb, nargs, 0).
