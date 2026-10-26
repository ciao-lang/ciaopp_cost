:- module(_, [p/1, r/1], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: the head cost of the resource r2 is given by a
% function, f_not_p/2, that fails for the head of p/1. The analysis
% reports it as an error. The cost in r2 of p/1 must then be the
% trivial one (ub inf, lb 0, plus the cost of r/1), and the rest must
% still be analyzed: the cost in r2 of r/1 and the costs in steps
% (before, the ub pass was lost for every predicate and resource).
%
% Expected: r/1: r2 1 and steps 1 (ub and lb). p/1: r2 ub inf and lb 1,
% steps 2 (ub and lb).

:- resource r2.
:- head_cost(ub, r2, f_not_p).
:- head_cost(lb, r2, f_not_p).
:- literal_cost(ub, r2, 0).
:- literal_cost(lb, r2, 0).
:- load_resource_module(ciaopp_tests(resources_examples/failing_cost_function_rt)).

:- entry p(X) : var(X).
p(X) :- r(X).

:- entry r(X) : var(X).
r(a).
