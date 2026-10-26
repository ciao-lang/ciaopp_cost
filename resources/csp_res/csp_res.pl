:- module(csp_res, [], [assertions]).

:- doc(author, "Edison Mera").

%
%  This file contains the procedures for estimating the number of solutions
%  of a CSP.
%

:- reexport(resources(csp_res/constraint_res),
        [
            arithmetic_op/1,
            linear_arithmetic_constraints/3
        ]).
:- reexport(resources(csp_res/csp__res), [csp/4]).
:- reexport(resources(csp_res/csp_unfold_res),
        [
            test_predicate/1,
            unfoldable/5
        ]).
