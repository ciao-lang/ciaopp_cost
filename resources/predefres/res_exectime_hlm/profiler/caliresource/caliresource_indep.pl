:- module(caliresource_indep, [],
        [fsyntax, assertions, unittestdecls, regtypes]).

:- use_module(library(write), [portray_clause/1]).
:- use_module(library(stream_utils), [output_to_file/2]).
:- use_module(predefres(res_common_gen), [update_output_to_file/2]).
:- use_module(library(aggregates)).
:- use_module(library(lists), [member/2]).
:- use_module(ciaopp(frontend_driver), [module/1]).
:- use_module(ciaopp(analyze_driver), [analyze/1]).
:- use_module(ciaopp(infer/infer_db)).
:- use_module(ciaopp(frontend_driver), [entry_assertion/3]).
:- use_module(profcost(profconfig)).
:- use_module(resources(res_assrt_defs/resources_lib), [get_all_resources/1]).
:- use_module(resources(resources_basic)).
:- use_module(engine(hiord_rt), [this_module/1]).
:- use_module(engine(messages_basic), [display_list/1]).
:- use_module(engine(stream_basic), [absolute_file_name/2]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% plugin-like modules that define analyzers: -- EMM
:- use_module(resources(resources), []).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- doc(author, "Edison Mera").

:- doc(module, "This module do not depend of auto generated modules.").

:- export(analyze_calibration_tests/0).
analyze_calibration_tests :-
    setof(Module, module_calibrate(Module), ML),
    absolute_file_name(profcost(caliresource), File0),
    atom_concat(File1, '.pl',               File0),
    atom_concat(File1, '_cost_inferred.pl', File),
    update_output_to_file(calibration_tests_dump(ML), File).

:- export(calibration_tests_dump/1).
calibration_tests_dump(ML) :-
    display_list([
            '%% Warning!!! This module was auto generated in ',
            ~this_module, '\n',
            '%% Do not change it or the changes made by you will be lost\n'
        ]),
    (
        member(Module, ML),
        proc_benchmarks(profcost(caliresource/Module)),
        fail
    ;
        true
    ),
    get_all_resources(A),
    portray_clause(valid_resources(A)).

:- export(proc_benchmarks/1).
proc_benchmarks(Module) :-
    output_to_file(apply_analysis(Module), '/dev/null'),
    write_bench_models,
    write_bench_metrics,
    !.

:- export(apply_analysis/1).
apply_analysis(Module) :-
    module(Module),
    analyze(eterms),
    analyze(shfr),
    analyze(nfg),
    analyze(resources).

:- export(write_bench_models/0).
write_bench_models :-
    entry_assertion(PredName, _, _),
    current_inferred(resources, PredName, _, ub, _, CostFunctions),
    portray_clause(bench_model(PredName, CostFunctions)),
    fail
    ;
    true.

:- export(write_bench_metrics/0).
write_bench_metrics :-
    entry_assertion(Pred, ArgTypesIn, _),
    Approx = ub,
    current_inferred(resources, Pred, Metrics, Approx, _, ModelUpper),
    mark_used_metrics(Metrics, ModelUpper, UsedMetrics, _),
    portray_clause(bench_metric(Pred, ArgTypesIn, Metrics, UsedMetrics)),
    fail
    ;
    true.

:- export(current_inferred/6).
current_inferred(InferType, PredName, Metrics, Approx, Resources,
        CostFunctions) :-
    inferred(InferType, PredName, complexity(_Call_VarType,
            _Succ_VarType, _Mode, Metrics, _Mutex, _Solution_Det,
            _Out_Size, _Relation, Approx, Resources, CostFunctions,
            _Domain)).

:- export(current_inferred_resource/5).
current_inferred_resource(PredName, Metrics, Approx, Resources,
        CostFunctions) :-
    current_inferred(resources, PredName, Metrics, Approx, Resources,
        CostFunctions),
%       Top and bottom must be ignored:
    \+ (vector_is_infinite(CostFunctions)). %; vector_is_zero(Model) ).

:- export(module_calibrate/1).
module_calibrate(Module) :-
    pred_calibrate(Module: _Name / _Arity).


