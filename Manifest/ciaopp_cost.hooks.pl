:- module(_, [], [ciaobld(bundlehooks)]).

:- doc(title,  "Bundle Hooks for CiaoPP Cost componet").

% ============================================================================
:- doc(section, "Parts").
% Each part is a library directory, compiled when its flag is "yes" (a
% directory of its own, or left out of lib('src') by skip_lib/1).
% The parts are not distributed: their flags default to "yes" only when
% their sources are present.

:- use_module(library(system), [file_exists/1]).
:- use_module(library(bundle/bundle_paths), [bundle_path/3]).
:- use_module(library(bundle/bundle_flags), [get_bundle_flag/2]).

flag(nfgraph) {
    comment("Monovariant non-failure analysis (nfg)").
    details(
      % .....................................................................
      "Non-failure analysis based on the nfgraph library (ana_nf=nfg).\n"||
      "Defaults to \"yes\" when its sources are present.").
    valid_values(['yes', 'no']).
    %
    rule_default(Value) :- part_default('src/nfgraph', Value).
    %
    needs(yes, [path('src/nfgraph')]).
    %
    interactive([advanced]).
}.

flag(res_plai) {
    comment("Resource analysis as a PLAI domain (res_plai)").
    details(
      % .....................................................................
      "The res_plai, res_plai_stprf and sized_types analyses.\n"||
      "Defaults to \"yes\" when its sources are present.").
    valid_values(['yes', 'no']).
    %
    rule_default(Value) :- part_default('domains/resources', Value).
    %
    needs(yes, [path('domains/resources')]).
    %
    interactive([advanced]).
}.

flag(infercost) {
    comment("Cost and size analysis (infercost)").
    details(
      % .....................................................................
      "The steps_* and size_* analyses, and the checking of cost\n"||
      "assertions by intervals.  Defaults to \"yes\" when its sources\n"||
      "are present.").
    valid_values(['yes', 'no']).
    %
    rule_default(Value) :- part_default('infercost', Value).
    %
    needs(yes, [path('infercost')]).
    %
    interactive([advanced]).
}.

part_default(Rel, Value) :-
    ( file_exists(~bundle_path(ciaopp_cost, Rel)) -> Value = yes ; Value = no ).

% (hook)
skip_lib('src/nfgraph') :- \+ part_on(nfgraph).
% (hook)
lib('domains/resources') :- part_on(res_plai).
% (hook)
lib('infercost') :- part_on(infercost).
% (hook)
skip_lib('src/ctchecks') :- \+ ( part_on(infercost), part_on(res_plai) ).
% (hook) (granularity control of the part tr_parallel of ciaopp)
skip_lib('src/tr_parallel') :- \+ part_on(infercost).

part_on(Flag) :- get_bundle_flag(ciaopp_cost:Flag, yes).

% cond_config_fact(Flag, Value, Fact): ciaopp is compiled with the
% compilation fact Fact when Flag=Value (ciaopp_cost is a fragment of
% ciaopp, see its ciaopp_config.hooks.pl)
% (hook)
cond_config_fact(ciaopp_cost:nfgraph, yes, has_ciaopp_cost__nfgraph).
% (hook)
cond_config_fact(ciaopp_cost:res_plai, yes, has_ciaopp_cost__res_plai).
% (hook)
cond_config_fact(ciaopp_cost:infercost, yes, has_ciaopp_cost__infercost).

% ============================================================================

% Prepare source for build
% (hook)
prepare_build_bin :-
    prepare_build_resources.

% ===========================================================================

:- use_module(ciaobld(messages_aux), [normal_message/2]).

%% % TODO: Add as help for custom_run on this bundle
%%
%%      help_section("CiaoPP"),
%%      showcmd(calibrateciaopp, "ciaopp", [
%%           %1_______________________________________________
%%           "Calibrate for resource analysis (for 'ciaopp')"
%%         ]),
%%      showcmd(save_calibrateciaopp, "ciaopp", [
%%           %1_______________________________________________
%%           "Save the current calibration results (for 'ciaopp')"
%%         ]),
%%      showcmdsep.

% TODO: create a separate hook?
prepare_build_resources :-
    % prepare_res_wamcode, % TODO: restore?
    restore_calibration_results.

% ---------------------------------------------------------------------------

% TODO: not distributed

% :- use_module(ciaobld(ciaoc_aux), [invoke_ciaosh_batch/1]).
% 
% prepare_res_wamcode :-
%     normal_message("generating auto created modules for res_wamcode", []),
%     %
%     invoke_ciaosh_batch([
%       use_module(predefres(res_wamcode/res_wamcode_gen)),
%       res_wamcode_gen:res_wamcode_gen,
%       halt
%     ]).

% ---------------------------------------------------------------------------

:- use_module(ciaobld(ciaoc_aux), [invoke_ciaosh_batch/1]).

:- use_module(library(llists), [flatten/2]).
:- use_module(library(lists),  [append/3]).

restore_calibration_results :-
    % TODO: 'loading' just copy files here
    normal_message("restoring previous profiling results", []),
    In = [
      use_module(ciaopp_tests(resources/resources_tests_utils)),
      resources_tests_utils:restore_all_profiling_results
    ],
    do_calibrate(~gen_load_results_cmd(In)).

% (hook)
custom_run(save_calibrateciaopp, []) :- !,
    save_calibration_results.

save_calibration_results :-
    normal_message("saving current profiling results", []),
    In = [
      use_module(ciaopp_tests(resources/resources_tests_utils)),
      resources_tests_utils:save_all_profiling_results
    ],
    do_calibrate(~gen_load_results_cmd(In)).

% (hook)
custom_run(calibrateciaopp, []) :- !,
    gen_calibrate.

gen_calibrate :-
    normal_message("calibration of execution time analysis", []),
    do_calibrate(~gen_calibrate_cmd).

gen_calibrate_cmd := ~flatten([
            ~gen_common_cmd,
            message(note, 'Platform independent step, analyzing calibrators'),
            make_po(profcost(caliresource/caliresource_indep)),
            use_module(profcost(caliresource/caliresource_indep)),
            analyze_calibration_tests,
            make_po(profcost(caliresource/caliresource_cost)),
            message(note, 'Platform dependent step, generating cost models'),
            use_module(profcost(caliresource/caliresource_dep)),
            fill_all_model_params,
            halt
        ]).

gen_load_results_cmd(In) := ~flatten([
            In,
            ~gen_common_indep_cmd,
            use_module(profcost(caliresource/caliresource_dep_utils)),
            res_exectime_hlm_gen_all,
            halt
        ]).

gen_data_table_cmd := ~flatten([~gen_common_cmd, halt]).

gen_common_cmd := ~append(~gen_common_indep_cmd, ~gen_common_dep_cmd).

gen_common_indep_cmd([
            use_module(engine(messages_basic), [message/2]),
            message(note, 'Platform independent step, generating calibrators'),
            use_module(profcost(caliresource/caliresource_gen)),
            generate_calibration_tests,
            generate_calibration_measures(5),
            message(note, 'Platform independent step for arithmetics'),
            use_module(predefres(res_arith/res_arith_gen)),
            res_arith_gen_indep
        ]).

gen_common_dep_cmd([
            use_module(engine(messages_basic), [message/2]),
            message(note, 'Platform dependent step, measuring times'),
            use_module(profcost(caliresource/caliresource_gen_data)),
            % for papers, 250, but to save time set to 100 iterations
            generate_data_table(100, ticks),
            message(note, 'Platform dependent step, timing model for arithmetics'),
            use_module(profcost(calibuil)),
            calibrate_builtins(100, ticks),
            res_arith_gen_dep
        ]).

do_calibrate(GenCommands) :-
    Cmds = [use_module(engine(runtime_control), [set_prolog_flag/2]),
            set_prolog_flag(read_assertions,      no),
            set_prolog_flag(runtime_checks,       no)|GenCommands],
    invoke_ciaosh_batch(Cmds).

% ===========================================================================
:- doc(section, "Tests and Benchmarks").
% TODO: Add bundle defs for unit tests, integration tests, regression
%   tests, etc.

:- use_module(ciaobld(ciaoc_aux), [invoke_ciaosh_batch/2]).
% :- use_module(ciaobld(ciaoc_aux), [runtests_dir/2]).

% TODO: add options in 'ciao test' to filter tests
% % (hook)
% custom_run(resources_test, []) :- !,
%     resources_runtests.

% (hook)
test :- !,
    % (Execute the short regression tests, tests/resources_dist)
    resources_runtests(resources_dist, resources_dist_tests).
    % (Execute test assertions in source)
    % TODO: incomplete, add other lib or src directories in ciaopp?
    % TODO: disable, execution mechanism is too slow
    %runtests_dir(ciaopp_cost, 'resources'),
    %runtests_dir(ciaopp_cost, 'infercost').

% (LR) Adding small temporary trusted regr_tests for res_plai. Cf #501.
% (hook)
custom_run(regrtests_resplai_tmp_trusted, []) :- !,
    normal_message("Running ciaopp/res_plai small trusted (tmp) regression tests", []),
    working_directory(ThisDir, ~bundle_path(ciaopp_cost, 'tests/res_plai')),
    % We use ciaosh rather than a ciaoc executable since all tests are run through
    %  process calls to ciaopp executable, and we thus wouldn't gain much from an
    %  additionnal compilation pass.
    invoke_ciaosh_batch([
      use_module(res_plai_tests),
      (res_plai_tests:run_tests -> halt(0); halt(1))
    ], [status(S)]),
    working_directory(_, ThisDir),
    S = 0.


% TODO: very slow! run ciaopp from executables to avoid issues with
%   dangling choicepoints in multifile predicates (FIXME)

% :- use_module(ciaobld(ciaoc_aux), [invoke_ciaosh_batch/1]).
%
% resources_runtests :-
%     invoke_ciaosh_batch([
%       use_module(ciaopp_tests(resources/resources_tests)),
%       resources_tests:do_tests(check)
%     ]).

:- use_module(ciaobld(ciaoc_aux), [invoke_ciaoc/1]).
:- use_module(library(system), [working_directory/2]).
:- use_module(library(process), [process_call/3]).

% (hook)
% The exhaustive regression tests (tests/resources): they also need
% the parts nfgraph and infercost.
% (hook)
custom_run(resources_fulltests, []) :- !,
    resources_runtests(resources, resources_tests).

resources_runtests(SubDir, Main) :-
    bundle_path(ciaopp_cost, ~atom_concat('tests/', SubDir), Dir),
    working_directory(OldDir, Dir),
    invoke_ciaoc([Main]),
    process_call(Main, [], [status(S)]),
    working_directory(_, OldDir),
    S = 0.
