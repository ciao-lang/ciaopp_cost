:- module(_, [], [assertions]).

:- use_module(library(math)).
:- use_module(profcost(profconfig)).
:- use_module(profcost(caliresource/caliresource_basic)).


:- export(params_MRSS/2).
params_MRSS(Params, MRSS) :-
    params_RSS(Params, RSS),
    params_Rows(Params, Rows),
    params_Cols(Params, Cols),
    mrss(RSS, Rows, Cols, MRSS).

:- export(params_Covariance/2).
params_Covariance(Params, Covariance) :-
    params_XXT(Params, XXT),
    params_Cols(Params, Cols),
    params_MRSS(Params, MRSS),
    covariance(XXT, Cols, MRSS, Covariance).

:- export(params_Variance/2).
params_Variance(Params, Variance) :-
    params_Covariance(Params, Covariance),
    variance(Covariance, Variance).

:- export(params_StdError/2).
params_StdError(Params, StdError) :-
    params_Variance(Params, Variance),
    stderror(Variance, StdError).

:- export(params_TValue/2).
params_TValue(Params, TValue) :-
    params_Solution(Params, Solution),
    params_StdError(Params, StdError),
    tvalue(StdError, Solution, TValue).

:- export(params_LowerBoundSolution/2).
params_LowerBoundSolution(Params, LowerBoundSolution) :-
    confidence_interval(Z),
    params_BoundSolution(-Z, Params, LowerBoundSolution).

:- export(params_UpperBoundSolution/2).
params_UpperBoundSolution(Params, LowerBoundSolution) :-
    confidence_interval(Z),
    params_BoundSolution(Z, Params, LowerBoundSolution).

:- export(params_BoundSolution/3).
params_BoundSolution(Z, Params, BoundSolution) :-
    params_Solution(Params, Solution),
    params_StdError(Params, StdError),
    bound_solution(StdError, Z, Solution, BoundSolution).
