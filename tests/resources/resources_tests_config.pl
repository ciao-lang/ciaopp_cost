:- module(_, [], [fsyntax]).

% Declare a test
:- export(restest_mod/3).
:- discontiguous(restest_mod/3).

%% runtests_dir(ciaopp_cost, 'tests/resources_examples'),
restest_mod(M, ciaopp_tests(resources_examples/M), [java]) :- example_java(M).
example_java('BST').
example_java('CellPhone').
example_java('Client').
example_java('Dhrystone').
example_java('Fact').
example_java('Fib').
example_java('Files').
example_java('Files_2').
example_java('Join').
example_java('Screen').
example_java('SensorNetwork').
example_java('SensorNetworkLoop').

%% DIRECTORY: ciaopp_cost/tests/resources_examples/
restest_mod(M, ciaopp_tests(resources_examples/M), Opts) :-
    example_ciao(M, Opts).
example_ciao(prefixSums, [steps_ualb]).
example_ciao(minsort, [steps_ualb]).
example_ciao(msplit, [steps_ualb]).
example_ciao(concrete_list_1, [steps_ualb]).
example_ciao(complex_math_recursion_1, []).
example_ciao(complex_math_recursion_2, []).
example_ciao(compound_resources, []).
% example_ciao(hanoi_1, []). % TODO: requires 'costmodel_wam'
example_ciao(pqr_cm, [steps_ualb]).
example_ciao(pqr, [steps_ualb]).
example_ciao(pqr_2, [steps_ualb]).
example_ciao(fib_1, [steps_ualb]).
example_ciao(fib_2, [steps_ualb]). % TODO: not in tests?
example_ciao(fib_hlm, [steps_ualb]). % TODO: not in tests?
example_ciao(testbuiltin, [steps_ualb]).
example_ciao(append_1, [steps_ualb]).
example_ciao(append_hlm, [steps_ualb]).
example_ciao(bad_measure, [steps_ualb]).
example_ciao(color_map_1, [steps_ualb]).
example_ciao(count, [steps_ualb]).
example_ciao(eight_queen_1, [steps_ualb]).
example_ciao(flat_1, [steps_ualb]).
example_ciao(flat_2, [steps_ualb]).
example_ciao(flat_3, [steps_ualb]).
example_ciao(flatten_1, [steps_ualb]).
example_ciao(iqueen5_1, [steps_ualb]). % TODO: not in tests?
example_ciao(list_diff_1, [steps_ualb]).
example_ciao(list_intersect_1, [steps_ualb]).
example_ciao(lists_sc, [steps_ualb]).
example_ciao(param_1, []).
example_ciao(partition_1, [steps_ualb]).
example_ciao(qsort_1, [steps_ualb]).
example_ciao(qsort_2, [steps_ualb]). % TODO: not in tests?
example_ciao(queen_1, [steps_ualb]).
example_ciao(reverse, [steps_ualb]).
example_ciao(reverse_1, [steps_ualb]).
example_ciao(reverse_2, [steps_ualb]). % TODO: not in tests?
example_ciao(reverse_3, []). % TODO: not in tests?
example_ciao(loop_aux_modes, []).
example_ciao(rtests, []).
example_ciao(schedule, [steps_ualb]).
example_ciao(subst_exp_1, [steps_ualb]).
example_ciao(union_1, []).
example_ciao(union_2, []). % TODO: not in tests?
example_ciao(trust_glb, []).
example_ciao(failing_clause, []).
example_ciao(cut_nonfailure, []).
example_ciao(unused_clauses, []).
example_ciao(size_bot_ub, []).
example_ciao(cost_top_fallback, []).
example_ciao(body_unif_size, []).
example_ciao(geometric_sum_symbolic, [steps_ualb]).
example_ciao(exp_sum_coeff, [steps_ualb]).
example_ciao(divide_conquer_size, []).
example_ciao(unsupported_arith_size, [steps_ualb]).
example_ciao(unanalyzable_component, []).
example_ciao(partial_cost_trust, []).
example_ciao(unnormalized_position, [steps_ualb]).
example_ciao(two_index_recurrence, []).
example_ciao(depth_nonground, []).
example_ciao(odd_power_max, []).
example_ciao(term_size_lb, [steps_ualb]).
example_ciao(squared_recursive_call, [steps_ualb]).
example_ciao(failing_cost_function, []).
example_ciao(unsolved_recurrence_lb, [steps_ualb]).
example_ciao(two_index_exclusive_lb, [steps_ualb]).
example_ciao(free_var_unification, []).
example_ciao(explicit_inf_cost, []).
example_ciao(exact_min_lb, [steps_ualb]).
example_ciao(min_of_clauses_lb, [steps_ualb]).
example_ciao(trusted_size4, []).
example_ciao(mixed_size_cluster, [steps_ualb]).
example_ciao(failure_cost, [steps_ualb]).
example_ciao(body_destructuring, []).
example_ciao(failure_cost_tests, [steps_ualb]).
example_ciao(cost_args_modes, [steps_ualb]).
example_ciao(trust_head_cost, [steps_ualb]).
example_ciao(never_entered_clause, [steps_ualb]).

%% DIRECTORY: ciaopp_cost/examples/resources/
%% runtests_dir(ciaopp_cost, 'examples/resources/general'),
restest_mod(M, ciaopp_tests(resources_examples/papers/general/M), Opts) :-
    example_general(M, Opts).
example_general(append, []).
example_general(client, []).
example_general(color_map, []).
% example_general(copy_files, []).
example_general(eval_polynom, []).
example_general(eight_queen, []).
example_general(fib_3, []).
% example_general(flat, []).        % Moved to bugs
example_general(grammar, []).
example_general(hanoi, []).
example_general(insert_stores_paper, []).
example_general(iqueen5, []).
example_general(nrev, []).
% example_general(perm, []). % TODO: requires res_wamcount (requires 'costmodel_wam')
example_general(power_set, [types(terms)]).
example_general(qsort_3, []).
example_general(send_files, [expected_failure]).
example_general(subst_exp, []).
example_general(zebra, []).

%% DIRECTORY: ciaopp_cost/examples/resources/
%% runtests_dir(ciaopp_cost, 'examples/resources/exectimehl'), %,
restest_mod(M, ciaopp_tests(resources_examples/papers/exectimehl/M), Opts) :-
    example_exectimehl(M, Opts).
example_exectimehl(polynom, []).
example_exectimehl(nrev_hlm, []).
example_exectimehl(powset, [types(terms)]).
example_exectimehl(powset_2, [types(terms)]).
example_exectimehl(palindro, []).
example_exectimehl(hanoi_hlm, []).
example_exectimehl(subst_exp_hlm, []).
example_exectimehl(list_intersect, []).
example_exectimehl(list_diff, []).
example_exectimehl(add_poly, []).
example_exectimehl(prog_control, []).

% TODO: requires 'costmodel_wam'
% %% DIRECTORY: ciaopp_cost/examples/resources/
% %% runtests_dir(ciaopp_cost, 'examples/resources/exectimell'),
% restest_mod(M, ciaopp_tests(resources_examples/papers/exectimell/M), Opts) :-
%     example_exectimell(M, Opts).
% example_exectimell(append_llm, []).
% example_exectimell(polynom_llm, []).
% example_exectimell(fib_llm, []).
% example_exectimell(hanoi_llm, []).
% example_exectimell(nreverse_llm, []).
% example_exectimell(palindro_llm, []).
% example_exectimell(powset_llm, [types(terms)]).
% example_exectimell(flatten_llm, []).
% example_exectimell(list_diff_llm, []).
% example_exectimell(list_inters_llm, []).
% example_exectimell(subst_llm, []).

%% DIRECTORY: ciaopp_cost/examples/resources/
%% runtests_dir(ciaopp_cost, 'examples/resources/rtchecks'),
restest_mod(M, ciaopp_tests(resources_examples/papers/rtchecks/M), []) :-
    example_rtchecks(M).
example_rtchecks(fib_4).
example_rtchecks(flatten_2).
example_rtchecks(qsort_4).
example_rtchecks(subst_exp_2).

%% DIRECTORY: ciaopp_cost/examples/resources/
%% runtests_dir(ciaopp_cost, 'examples/resources/minizinc'),
restest_mod(M, ciaopp_tests(resources_examples/papers/minizinc/M), []) :-
    example_minizinc(M).
example_minizinc(jobshop_nxn).
example_minizinc(langford).
example_minizinc(multidimknapsack_simple).
example_minizinc(oss).
example_minizinc(photo).
example_minizinc(queen_cp2).
example_minizinc(sudoku).

:- export(example_resources_blockchain/1).
%% DIRECTORY: ciaopp_cost/examples/resources/
%% runtests_dir(ciaopp_cost, 'examples/resources/resources_blockchain').
restest_mod(M, ciaopp_tests(resources_examples/papers/resources_blockchain/M), []) :-
    example_resources_blockchain(M).
example_resources_blockchain(addition).
example_resources_blockchain(append_2).
example_resources_blockchain('append-direct').
example_resources_blockchain(apply).
example_resources_blockchain(assertion_map).
example_resources_blockchain(assertion_map_etoff).
example_resources_blockchain(auction).
example_resources_blockchain(bytes).
example_resources_blockchain(cross_product).
example_resources_blockchain(example).
example_resources_blockchain(king_of_tez).
example_resources_blockchain(lambda).
example_resources_blockchain(lineal).
example_resources_blockchain(lock).
example_resources_blockchain(max_list).
example_resources_blockchain(michelson_arithmetic).
example_resources_blockchain(quadratic).
example_resources_blockchain(queue).
example_resources_blockchain(reverse_4).
example_resources_blockchain('reverse-direct').
example_resources_blockchain(set_management).
example_resources_blockchain(subset).
example_resources_blockchain(test_inline).
example_resources_blockchain(union).
example_resources_blockchain(zipper).

%% DIRECTORY: ciaopp_cost/examples/resources/
%% runtests_dir(ciaopp_cost, 'examples/resources/tutorial_dagstuhl17'),
restest_mod(M, ciaopp_tests(resources_examples/papers/tutorial_dagstuhl17/M), []) :-
    example_tutorial_dagstuhl(M).
example_tutorial_dagstuhl('ex2-sum-1-n-loop-or').
example_tutorial_dagstuhl('ex1-2-ftrust-or').
example_tutorial_dagstuhl('ex1-0-or').
example_tutorial_dagstuhl('ex1-1-2res-pc-or').
example_tutorial_dagstuhl('ex1-5-ftrust-loop-or').
example_tutorial_dagstuhl('ex1-1-1res-pc-or').
example_tutorial_dagstuhl('ex1-3-loop-list-1res-or').
example_tutorial_dagstuhl('ex1-3-loop-counter-or').
example_tutorial_dagstuhl('ex1-6-1loop-ftrust-or').
example_tutorial_dagstuhl('ex1-7-2loops-ftrust-or').
% example_tutorial_dagstuhl('gen_bench_list').  VP: Missing
example_tutorial_dagstuhl('ex1-1-2res-or').
example_tutorial_dagstuhl('ex3-prod-1-n-rec-or').
example_tutorial_dagstuhl('ex3-prod-1-n-loop-or').
example_tutorial_dagstuhl('ex1-3-loop-list-2res-or').

% TODO: Not connected
%% DIRECTORY: ciaopp_extra/examples/resource_analysis_verification/
%%   candidates/hanoi.pl
%%   candidates/eval_polynom.pl
%%   candidates/send_files.pl
%%   candidates/flat.pl
%%   candidates/eight_queen.pl
%%   candidates/iqueen5.pl
%%   mono_variant_param_resources/fib_3.pl
%%   mono_variant_param_resources/qsort_3.pl
%%   mono_variant_param_resources/zebra.pl
%%   mono_variant_param_resources/subst_exp.pl
%%   mono_variant_param_resources/client.pl
%%   mono_variant_param_resources/perm.pl
%%   mono_variant_param_resources/grammar.pl
%%   mono_variant_param_resources/insert_stores_paper.pl
%%   mono_variant_param_resources/color_map.pl

% restest_mod(M, ciaopp_tests(resource_analysis_verification_examples/papers/mono_variant_param_resources/M), []) :-
%     example_playground_mono(M).
% example_playground_mono(client_res).
% example_playground_mono(client_types).
% example_playground_mono(color_map).
% example_playground_mono(color_map_res).
% example_playground_mono(fib_3).
% example_playground_mono(grammar).
% example_playground_mono(grammar_res).
% example_playground_mono(insert_stores_paper).
% example_playground_mono(insert_stores_paper_aux).
% example_playground_mono(nrev).
% example_playground_mono(perm).
% example_playground_mono(qsort_3).
% example_playground_mono(qsort_res).
% example_playground_mono(subst_exp).
% example_playground_mono(subst_exp_res).
% example_playground_mono(zebra).
% example_playground_mono(nrevf).

%===========================================================================

% NOTE: The following examples are marked as tests but not included in this
% module:
%
%   ciaopp_extra/bugs/Pending/resources/flat.pl
%   ciaopp_extra/bugs/Pending/eterms_bug/schedule.pl
%   ciaopp_extra/examples/Resource_verification/client.pl


