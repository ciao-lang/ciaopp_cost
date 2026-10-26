:- module(_, [p/0], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: r/0 has a trusted cost for one of the two resources
% of the module only (steps). The cost of r/0 for the other resource
% (foo) must be inferred, and both passes of the analysis must be
% performed for all the predicates (before, the ub pass was lost,
% without any message, for every predicate).
%
% Expected: r/0: steps ub 7 (trusted) and lb 1, foo 1 (ub and lb).
% p/0: steps ub 8 and lb 2, foo 2 (ub and lb).

:- resource foo.
:- head_cost(ub, foo, 1).
:- head_cost(lb, foo, 1).
:- literal_cost(ub, foo, 0).
:- literal_cost(lb, foo, 0).

:- entry p.
p :- r.

% Trust for steps only; nothing about foo.
:- trust pred r + cost(ub, steps, 7).
r.
