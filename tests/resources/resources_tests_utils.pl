:- module(resources_tests_utils, [
    save_all_profiling_results/0,
    restore_all_profiling_results/0,
    preprocess_output/2,
    error_msgs/1,
    test_status/1
], [assertions, dcg, nativeprops, fsyntax, regtypes]).

:- use_module(library(bundle/bundle_paths), [bundle_path/3]).
:- use_module(library(pathnames), [path_concat/3]).
:- use_module(library(system)).
:- use_module(library(system_extra), [mkpath/1, replace_strings/3]).
:- use_module(engine(stream_basic)).
:- use_module(library(read)).
:- use_module(library(write), [portray_clause/1]).
:- use_module(library(terms)).
:- use_module(predefres(res_common_gen), [update_output_to_file/2, update_copy_file/2]).

:- doc(author, "Edison Mera (original)").
:- doc(author, "Jose F. Morales (minor)").

:- doc(module, "This module contains predicates to maintain
   platform-dependent resource models.").

% ------------------------------------------------------------------------
%! # Regular Types

:- export(test_status/1).

:- doc(test_status(Status), "@var{Status} represents the status of a
   test. It can be any of:

@begin{enumerate}
@item{@tt{pass}} If the test passed;
@item{@tt{fail}} If the test fail;
@item{@tt{regressed}} If there was a regression;
@item{@tt{xfail}} If the test failed and it was expected to fail;
@item{@tt{xpass}} If the test passed, but it was expected to fail.
@end{enumerate}").

:- regtype test_status(Status) # "@var{Status} represents the status of a test.".

test_status(pass).
test_status(fail).
test_status(regressed).
test_status(xfail).
test_status(xpass).

% ---------------------------------------------------------------------------

:- use_module(engine(system_info), [get_platform/1]).
profiling_platform := ~get_platform.

save_platform(Platform) :-
    saved_platform_pl(PFileName),
    update_output_to_file(portray_clause((:- platform(Platform))), PFileName).

load_platform(Platform) :-
    saved_platform_pl(PFileName),
    open(PFileName, read, OS),
    read(OS, Term),
    close(OS),
    Term = (:- platform(Platform)).

% ---------------------------------------------------------------------------

:- pred save_all_profiling_results/0 + (not_fails, is_det) # "Save the
    results of the profiler in the directory
    resources(saved_results).".

save_all_profiling_results :-
    Platform = ~profiling_platform,
    save_platform(Platform),
    % TODO: requires 'costmodel_wam'
    % save_profiling_results_llm(Platform),
    save_profiling_results_arith(Platform),
    save_profiling_results_hlm(Platform).

:- pred restore_all_profiling_results/0 + (not_fails, is_det) # "Load the
    previous saved results of the profiler.  Note that it will
    overwrite the profiling results of a previous calibration.".

restore_all_profiling_results :-
    load_platform(Platform),
    % TODO: requires 'costmodel_wam'
    % restore_profiling_results_llm(Platform),
    restore_profiling_results_hlm(Platform),
    restore_profiling_results_arith(Platform).

get_saved_results_dir := ~bundle_path(ciaopp_cost, 'resources/saved_results').

% ---------------------------------------------------------------------------
% %! # LLM
%
% restore_profiling_results_llm(Platform) :-
%     mkpath(~calibrator_tm_dir),
%     CalibratorTm0 = ~atom_concat(['calibrator_', Platform, '_tm.pl']),
%     copy_file(~path_concat(~get_saved_results_dir, CalibratorTm0),
%               ~calibrator_tm,
%               [overwrite]).
% 
% save_profiling_results_llm(Platform) :-
%     CalibratorTm0 = ~atom_concat(['calibrator_', Platform, '_tm.pl']),
%     copy_file(~calibrator_tm,
%               ~path_concat(~get_saved_results_dir, CalibratorTm0),
%               [overwrite]).
% 
% calibrator_tm_dir(CalibratorTmDir) :-
%     % (defined in the 'costmodel_wam' bundle)
%     Dir = ~bundle_path(costmodel_wam, 'src/estimate'),
%     PlatformDir = ~atom_concat('_', ~profiling_platform),
%     CalibratorTmDir = ~path_concat(Dir, PlatformDir).
% 
% :- push_prolog_flag(multi_arity_warnings, off).
% 
% calibrator_tm(Dir) := ~path_concat(Dir, 'calibrator_tm.pl').
% 
% calibrator_tm := ~path_concat(~calibrator_tm_dir, 'calibrator_tm.pl').
% 
% :- pop_prolog_flag(multi_arity_warnings).

% ---------------------------------------------------------------------------
%! # HLM

:- use_module(predefres(res_exectime_hlm/res_exectime_hlm_gen), [
    compound_model_name/3,
    get_dep_file_name/3,
    selected_resources/2,
    get_res_exectime_hlm_dir/1]).
:- use_module(profcost(caliresource/caliresource_cost), [valid_resources/1]).

save_profiling_results_hlm(Platform) :-
    valid_resources(AllResources),
    get_res_exectime_hlm_dir(SDir),
    get_saved_results_dir(TDir),
    copy_profiling_results(SDir, TDir, Platform, AllResources).

restore_profiling_results_hlm(Platform) :-
    get_saved_results_dir(SDir),
    get_res_exectime_hlm_dir(TDir),
    mkpath(TDir),
    valid_resources(AllResources),
    copy_profiling_results(SDir, TDir, Platform, AllResources).

copy_profiling_results(SDir, TDir, Platform, AllResources) :-
    ( % (failure-driven loop)
      selected_resources(AllResources, Resources),
      copy_profiling_result(SDir, TDir, Platform, AllResources, Resources),
      fail
    ; true
    ).

copy_profiling_result(SDir, TDir, Platform, AllResources, Resources) :-
    compound_model_name(AllResources, Resources, Resource),
    get_dep_file_name(Resource, Platform, FileName),
    path_concat(SDir, FileName, SFileName),
    path_concat(TDir, FileName, TFileName),
    update_copy_file(SFileName, TFileName).

% ------------------------------------------------------------------------
%! # Preprocess output
%
% Predicates to replace strings which could cause false regressions in
% `stdout` and `stderr` output.
%

:- pred preprocess_output(String0, String1)
   : ( string(String0), var(String1) )
   => ( string(String0), string(String1) )
   # "@var{String1} is the result of replacing `$CIAOROOT` by
     \"CIAOROOT\" and the name of the default profiling platform by
     \"PLATFORM\" in @var{String0}.".

preprocess_output(String) := ~replace_ciaoroot(~replace_platform(String)).

%! ## Replace PLATFORM
%
% Replace profiling platfotms by the string "PLATFORM".
%

:- use_module(library(aggregates), [findall/3]).
:- use_module(library(hiordlib), [maplist/3]).

replace_platform(String) := ~replace_strings(~platforms_substitutions, String).

% TODO: Precalculate, store and read.
platforms_substitutions(Subst) :-
    findall(Platform, profiling_platform(Platform), Platforms),
    maplist(atom_codes, Platforms, PlatformStrs),
    maplist(add_subst_rhs("PLATFORM"), PlatformStrs, Subst).

add_subst_rhs(Subst, Platform) := [Platform, Subst].

%! ## Replace CIAOROOT
%
% Replace the value of the environment variable $CIAOROOT by the
% string "CIAOROOT".
%

:- use_module(engine(internals), [ciao_root/1]).

replace_ciaoroot(String) :=
    ~replace_strings([[~atom_codes(~ciao_root), "CIAOROOT"]], String).

%! ## Error message filter
%
% Predicates to filter error message lines.
%

error_msgs(ErrString) :-
    search_err_msgs(ErrString, _).

search_err_msgs([],[]) :- !, fail.
search_err_msgs --> is_error, !.
search_err_msgs --> discard_line, search_err_msgs.

is_error --> "ERROR".

discard_line([],[]) :- !.
discard_line --> "\n", !.
discard_line --> [_], discard_line.

% ---------------------------------------------------------------------------
%! # Arith

mod_arith_dep(Platform) := ~atom_concat(['res_arith_', Platform, '_dep']).

saved_res_arith_dep(Platform) := ~path_concat(~get_saved_results_dir, ~atom_concat(~mod_arith_dep(Platform), '.pl')).

curr_res_arith_dep(Platform) := ResArithDep :-
    Dir = ~bundle_path(ciaopp_cost, 'resources/predefres/res_arith'),
    PlatformAuto = ~atom_concat(~mod_arith_dep(Platform), '_auto.pl'),
    ResArithDep = ~path_concat(Dir, PlatformAuto).

saved_platform_pl := ~path_concat(~get_saved_results_dir, 'platform.pl').

save_profiling_results_arith(Platform) :-
    update_copy_file(~curr_res_arith_dep(Platform),
                     ~saved_res_arith_dep(Platform)).

restore_profiling_results_arith(Platform) :-
    update_copy_file(~saved_res_arith_dep(Platform),
                     ~curr_res_arith_dep(Platform)).
