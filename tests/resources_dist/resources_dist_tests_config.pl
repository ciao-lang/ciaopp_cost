:- module(resources_dist_tests_config, [], [assertions]).

:- doc(title, "Tests of the short suite of the resource analysis").

:- doc(module, "Each program here was copied from
   @tt{tests/resources_examples}; its expected output was checked
   against concrete runs of the program before it was saved.").

:- export(restest_mod/3).
% restest_mod(Name, Spec, Opts): the test Name is the program Spec,
% analyzed with the options Opts (types(T): the types analysis, eterms
% by default).
restest_mod(M, ciaopp_tests(resources_dist/M), Opts) :- example(M, Opts).

% Examples
example(prefixSums, []).
example(msplit, []).
example(concrete_list_1, []).
example(bad_measure, []).
example(flatten_1, []).
example(param_1, []).
example(reverse, []).
example(reverse_3, []).
example(loop_aux_modes, []).

% Regression tests of fixed bugs
example(size_bot_ub, []).
example(cost_top_fallback, []).
example(body_unif_size, []).
example(geometric_sum_symbolic, []).
example(exp_sum_coeff, []).
example(divide_conquer_size, []).
example(unsupported_arith_size, []).
example(partial_cost_trust, []).
example(two_index_recurrence, []).
example(depth_nonground, []).
example(odd_power_max, []).
example(term_size_lb, []).
example(squared_recursive_call, []).
example(unsolved_recurrence_lb, []).
example(two_index_exclusive_lb, []).
example(free_var_unification, []).
example(explicit_inf_cost, []).
example(exact_min_lb, []).
example(min_of_clauses_lb, []).
example(trusted_size4, []).
example(mixed_size_cluster, []).
