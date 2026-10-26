:- module(profdb, [], [datafacts]).

:- export(builtin_time_pred/2).
:- data builtin_time_pred/2.

% step_time(Name, Constant, Min, Max, Relation, Error, PercentError),

% contains the coefficients of the cost model (may be more than 1)

:- export(global_model_params/2).
:- data global_model_params/2.

:- export(model_params/3).
:- data model_params/3.
:- export(data_table/5).
:- data data_table/5.

:- export(cleanup_data_table_db/0).
cleanup_data_table_db :-
    retractall_fact(data_table(_, _, _, _, _)).
