:- module(_, [], [assertions]).

:- use_package(predefres(res_exectime)).
:- use_module(engine(runtime_control), [statistics/2]).

%(multifile)
resource_usage(exectime, T) :- statistics(walltime, [T|_]).
