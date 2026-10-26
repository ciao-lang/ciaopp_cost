:- module(_, [], [assertions]).

% TODO: make this operations lazy (?, old comment)

:- export(params_Rows/2).
params_Rows(params(_Rows, _Cols, _XXT, _Solution, _RSS), _Rows).
:- export(params_Cols/2).
params_Cols(params(_Rows, _Cols, _XXT, _Solution, _RSS), _Cols).
:- export(params_XXT/2).
params_XXT(params(_Rows, _Cols, _XXT, _Solution, _RSS), _XXT).
:- export(params_Solution/2).
params_Solution(params(_Rows, _Cols, _XXT, _Solution, _RSS), _Solution).
:- export(params_RSS/2).
params_RSS(params(_Rows, _Cols, _XXT, _Solution, _RSS), _RSS).
