:- package(res_calls).
:- use_package(resdefs).

% Declare a parametric resource, the number of calls to predicate
% Pred:
:- resource calls(Pred).

% Set the cost of entering a predicate to that returned by f_calls,
% where Pred is the predicate we want to count the calls to.
:- head_cost(ub, calls(_), f_calls(Pred)).
:- head_cost(lb, calls(_), f_calls(Pred)).

% Load into the cost analyzer the file containing the definition of f_calls.
:- load_resource_module(predefres(res_calls/res_calls_res)).

% Do not increase the cost in calls to body literals (it is done when
% entering the clause head).
:- literal_cost(ub, calls(Pred), 0). 
:- literal_cost(lb, calls(Pred), 0).

:- trust_default + cost(ub, calls(_Pred), 0).
:- trust_default + cost(lb, calls(_Pred), 0).


