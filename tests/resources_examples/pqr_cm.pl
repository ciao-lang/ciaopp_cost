:- module(pqr_cm, [p/2, delta_res_steps/2, call_res_steps/2], [
            assertions,
            basicmodes,
            regtypes,
            resdefs,
            library(resdefs/resources_decl)
        ]).

:- entry p(+X, +Y).

:- regtype zero/1.
zero(0).

:- regtype one/1.
one(1).

:- trust comp p(X, Y) + ( head_cost(ub, res_steps, 1),
        literal_cost(ub, res_steps, 0) ).

p(X, Y) :- q(X), r(Y).


:- trust comp q(+X) + (cost(ub, res_steps, 6)).

q(_).

:- trust comp r(+X) + (cost(ub, res_steps, 5)).

r(_).


%% RESOURCES 
:- resource res_steps.

:- literal_cost(ub, res_steps, call_res_steps).

delta_res_steps(_, 1) :- !.
call_res_steps(_, 0) :- !.

:- load_resource_module(ciaopp_tests(resources_examples/pqr_cm)).
