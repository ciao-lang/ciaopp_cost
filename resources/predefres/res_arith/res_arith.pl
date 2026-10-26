:- package(res_arith).
:- use_package(resdefs).

:- include(predefres(res_arith/res_arith_each_decl_auto)).
:- include(predefres(res_arith/res_arith_each_assr_auto)).

:- load_resource_module(predefres(res_arith/res_arith_each_res)).

:- resource arith.

:- load_resource_module(predefres(res_arith/res_arith_res)).

:- include(predefres(res_arith/res_arith_assr_auto)).
:- include(predefres(res_arith/res_arith_auto)).

:- head_cost(ub, arith, 0).
:- head_cost(lb, arith, 0).

:- literal_cost(ub, arith, f_arith).
:- literal_cost(lb, arith, f_arith).

:- trust_default + cost(ub, arith, 0).
:- trust_default + cost(lb, arith, 0).
