:- package(res_steps).
:- use_package(resdefs).

% Give a name to the resource:
:- resource steps.

% Set the cost of entering a predicate (when analyzing a clause head)
% to 1.
:- head_cost(ub, steps, 1).
:- head_cost(lb, steps, 1).

% Do not increase steps in calls to body literals (we do it when
% entering the clause head).
:- literal_cost(ub, steps, 0).
:- literal_cost(lb, steps, 0).

:- default_cost(lb, steps,0).
:- default_cost(ub, steps,inf).

% Use 0 as defaults.
:- trust_default + cost(ub, steps, 0).
:- trust_default + cost(lb, steps, 0).
