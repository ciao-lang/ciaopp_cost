:- module(testcollection_regr_res_plai_tmp_trusted, [], [ciaopp_tests(ciaopp_regrtest)]).

% Test collection of a few res_plai tests for which the output is trusted to be correct and precise on 31/01/23


% ---------------------------------------------------------------------------
% Declarations/Configuration
domain(res_plai).
pp_flag(math_system, builtin).
pp_flag(req_solver, builtin).

% Directory of regression data (to be compared to)
regr_data_subdir('Tests/plai/domains/res_plai/smalltmptrusted').

% ---------------------------------------------------------------------------
% Benchmarks

test(at_bundle(ciaopp_cost, 'examples/resource_analysis_verification/multi_variant_param_resources/append'),
     "Simple append predicate with res_steps, mostly as described in TPLP14.").
test(at_bundle(ciaopp_cost, 'examples/resource_analysis_verification/multi_variant_param_resources/dyade'),
     "list(list(num)) example, with multiplication, and equation type f(x+1,y)=1+y+f(x,y)").
test(at_bundle(ciaopp_cost, 'examples/resource_analysis_verification/multi_variant_param_resources/fact'),
     "Numerical example, classic factorial, expecting fact(...) in size output").
test(at_bundle(ciaopp_cost, 'examples/resource_analysis_verification/multi_variant_param_resources/listfact'),
     "list(num) example, building upon fact as pitched in TPLP14.").
