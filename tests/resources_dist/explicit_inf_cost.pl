:- module(_, [walk/1], [assertions, resdefs]).

% Regression case: an explicit inf as the value of head_cost/3 or
% literal_cost/3 (the documented default for upper bounds). The value
% was taken as the name of a cost function and called, so
% analyze(resources) aborted with an existence error for inf/2.
%
%  - r1: head_cost(ub, r1, inf), with a lower bound of 1 per clause.
%  - r2: literal_cost(ub, r2, inf), with a lower bound of 1 per literal.
%
% Expected: the analysis runs; walk/1 gets ub inf for both resources,
% lb length(A)+1 for r1 (one head per clause entered) and lb length(A)
% for r2 (one body literal per recursive call).

:- resource r1.
:- head_cost(lb, r1, 1).
:- head_cost(ub, r1, inf).

:- resource r2.
:- literal_cost(lb, r2, 1).
:- literal_cost(ub, r2, inf).

:- entry walk(A) : (list(A), ground(A)).

walk([]).
walk([_|T]) :- walk(T).
