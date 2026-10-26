:- module(caliresource_cost, [valid_resources/1,
            bench_metric/4, bench_model/2], []).

:- op(150, xfx, [$]).

:- discontiguous bench_metric/4.
:- discontiguous bench_model/2.

:- include(profcost(caliresource/caliresource_cost_inferred)).
:- include(profcost(caliresource/caliresource_cost_manual)).
