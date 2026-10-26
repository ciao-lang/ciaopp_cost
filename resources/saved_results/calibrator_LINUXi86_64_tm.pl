% -*- mode: ciao; -*-
:- true pred allocate/0
    + ( cost(ub, exectime, 441612/1000),
        cost(lb, exectime, 441612/1000),
        cost(me, exectime, 441612/1000),
        not_fails ).
:- true pred arith_add/3
    + ( cost(ub, exectime, 536928/1000),
        cost(lb, exectime, 536928/1000),
        cost(me, exectime, 536928/1000),
        not_fails ).
:- true pred arith_div/3
    + ( cost(ub, exectime, 583620/1000),
        cost(lb, exectime, 583620/1000),
        cost(me, exectime, 583620/1000),
        not_fails ).
:- true pred arith_mod/3
    + ( cost(ub, exectime, 579792/1000),
        cost(lb, exectime, 579792/1000),
        cost(me, exectime, 579792/1000),
        not_fails ).
:- true pred arith_mul/3
    + ( cost(ub, exectime, 521028/1000),
        cost(lb, exectime, 521028/1000),
        cost(me, exectime, 521028/1000),
        not_fails ).
:- true pred arith_sub/3
    + ( cost(ub, exectime, 617472/1000),
        cost(lb, exectime, 617472/1000),
        cost(me, exectime, 617472/1000),
        not_fails ).
:- true pred call/2
    + ( cost(ub, exectime, 76692/1000),
        cost(lb, exectime, 76692/1000),
        cost(me, exectime, 76692/1000),
        not_fails ).
:- true pred cut/1
    + ( cost(ub, exectime, 198588/1000),
        cost(lb, exectime, 198588/1000),
        cost(me, exectime, 198588/1000),
        not_fails ).
:- true pred deallocate/0
    + ( cost(ub, exectime, 59184/1000),
        cost(lb, exectime, 59184/1000),
        cost(me, exectime, 59184/1000),
        not_fails ).
:- true pred equal/2
    + ( cost(ub, exectime, 349800/1000),
        cost(lb, exectime, 349800/1000),
        cost(me, exectime, 349800/1000),
        not_fails ).
:- true pred equal/2
    + ( cost(ub, exectime, 607846/1000),
        cost(lb, exectime, 607846/1000),
        cost(me, exectime, 607846/1000),
        fails ).
:- true pred execute/2
    + ( cost(ub, exectime, 185964/1000),
        cost(lb, exectime, 185964/1000),
        cost(me, exectime, 185964/1000),
        not_fails ).
:- true pred fail/0
    + ( cost(ub, exectime, 0/1000),
        cost(lb, exectime, 0/1000),
        cost(me, exectime, 0/1000),
        fails ).
:- true pred get_constant_atom/2
    + ( cost(ub, exectime, 447828/1000),
        cost(lb, exectime, 447828/1000),
        cost(me, exectime, 447828/1000),
        not_fails ).
:- true pred get_constant_atom/2
    + ( cost(ub, exectime, 521388/1000),
        cost(lb, exectime, 521388/1000),
        cost(me, exectime, 521388/1000),
        fails ).
:- true pred get_constant_int/2
    + ( cost(ub, exectime, 391512/1000),
        cost(lb, exectime, 391512/1000),
        cost(me, exectime, 391512/1000),
        not_fails ).
:- true pred get_constant_int/2
    + ( cost(ub, exectime, 476784/1000),
        cost(lb, exectime, 476784/1000),
        cost(me, exectime, 476784/1000),
        fails ).
:- true pred get_level/1
    + ( cost(ub, exectime, 392256/1000),
        cost(lb, exectime, 392256/1000),
        cost(me, exectime, 392256/1000),
        not_fails ).
:- true pred get_list/2
    + ( cost(ub, exectime, 292464/1000),
        cost(lb, exectime, 292464/1000),
        cost(me, exectime, 292464/1000),
        not_fails ).
:- true pred get_struct/2
    + ( cost(ub, exectime, 463608/1000),
        cost(lb, exectime, 463608/1000),
        cost(me, exectime, 463608/1000),
        not_fails ).
:- true pred get_value/2
    + ( cost(ub, exectime, 564624/1000),
        cost(lb, exectime, 564624/1000),
        cost(me, exectime, 564624/1000),
        not_fails ).
:- true pred get_value/2
    + ( cost(ub, exectime, 472884/1000),
        cost(lb, exectime, 472884/1000),
        cost(me, exectime, 472884/1000),
        fails ).
:- true pred get_variable/2
    + ( cost(ub, exectime, 609156/1000),
        cost(lb, exectime, 609156/1000),
        cost(me, exectime, 609156/1000),
        not_fails ).
:- true pred proceed/0
    + ( cost(ub, exectime, 273168/1000),
        cost(lb, exectime, 273168/1000),
        cost(me, exectime, 273168/1000),
        not_fails ).
:- true pred put_a_constant_atom/2
    + ( cost(ub, exectime, 212724/1000),
        cost(lb, exectime, 212724/1000),
        cost(me, exectime, 212724/1000),
        not_fails ).
:- true pred put_a_constant_int/2
    + ( cost(ub, exectime, 180180/1000),
        cost(lb, exectime, 180180/1000),
        cost(me, exectime, 180180/1000),
        not_fails ).
:- true pred put_constant_atom/2
    + ( cost(ub, exectime, 424860/1000),
        cost(lb, exectime, 424860/1000),
        cost(me, exectime, 424860/1000),
        not_fails ).
:- true pred put_constant_int/2
    + ( cost(ub, exectime, 397416/1000),
        cost(lb, exectime, 397416/1000),
        cost(me, exectime, 397416/1000),
        not_fails ).
:- true pred put_value/2
    + ( cost(ub, exectime, 296460/1000),
        cost(lb, exectime, 296460/1000),
        cost(me, exectime, 296460/1000),
        not_fails ).
:- true pred retry_me_else/2
    + ( cost(ub, exectime, 365964/1000),
        cost(lb, exectime, 365964/1000),
        cost(me, exectime, 365964/1000),
        not_fails ).
:- true pred set_constant_atom/1
    + ( cost(ub, exectime, 333024/1000),
        cost(lb, exectime, 333024/1000),
        cost(me, exectime, 333024/1000),
        not_fails ).
:- true pred set_constant_int/1
    + ( cost(ub, exectime, 312888/1000),
        cost(lb, exectime, 312888/1000),
        cost(me, exectime, 312888/1000),
        not_fails ).
:- true pred set_variable/1
    + ( cost(ub, exectime, 332592/1000),
        cost(lb, exectime, 332592/1000),
        cost(me, exectime, 332592/1000),
        not_fails ).
:- true pred smaller/2
    + ( cost(ub, exectime, 369708/1000),
        cost(lb, exectime, 369708/1000),
        cost(me, exectime, 369708/1000),
        not_fails ).
:- true pred smaller/2
    + ( cost(ub, exectime, 266172/1000),
        cost(lb, exectime, 266172/1000),
        cost(me, exectime, 266172/1000),
        fails ).
:- true pred smaller_eq/2
    + ( cost(ub, exectime, 369996/1000),
        cost(lb, exectime, 369996/1000),
        cost(me, exectime, 369996/1000),
        not_fails ).
:- true pred smaller_eq/2
    + ( cost(ub, exectime, 1409902/1000),
        cost(lb, exectime, 1409902/1000),
        cost(me, exectime, 1409902/1000),
        fails ).
:- true pred trust_me/0
    + ( cost(ub, exectime, 368568/1000),
        cost(lb, exectime, 368568/1000),
        cost(me, exectime, 368568/1000),
        not_fails ).
:- true pred try_me_else/2
    + ( cost(ub, exectime, 423912/1000),
        cost(lb, exectime, 423912/1000),
        cost(me, exectime, 423912/1000),
        not_fails ).
:- true pred unequal/2
    + ( cost(ub, exectime, 354144/1000),
        cost(lb, exectime, 354144/1000),
        cost(me, exectime, 354144/1000),
        not_fails ).
:- true pred unequal/2
    + ( cost(ub, exectime, 264168/1000),
        cost(lb, exectime, 264168/1000),
        cost(me, exectime, 264168/1000),
        fails ).
:- true pred unify_variable(gnd, var)
    + ( cost(ub, exectime, 464616/1000),
        cost(lb, exectime, 464616/1000),
        cost(me, exectime, 464616/1000),
        not_fails ).
:- true pred unify_variable(var, gnd)
    + ( cost(ub, exectime, 491328/1000),
        cost(lb, exectime, 491328/1000),
        cost(me, exectime, 491328/1000),
        not_fails ).
:- true pred unify_variable(int, int)
    + ( cost(ub, exectime, 438252/1000),
        cost(lb, exectime, 438252/1000),
        cost(me, exectime, 438252/1000),
        not_fails ).
:- true pred unify_variable(lst(1), lst(1))
    + ( cost(ub, exectime, 1224216/1000),
        cost(lb, exectime, 1224216/1000),
        cost(me, exectime, 1224216/1000),
        not_fails ).
:- true pred unify_variable(atm, atm)
    + ( cost(ub, exectime, 668712/1000),
        cost(lb, exectime, 668712/1000),
        cost(me, exectime, 668712/1000),
        not_fails ).
:- true pred unify_variable(str, str)
    + ( cost(ub, exectime, 941604/1000),
        cost(lb, exectime, 941604/1000),
        cost(me, exectime, 941604/1000),
        not_fails ).
:- true pred unify_variable(lst(100), lst(100))
    + ( cost(ub, exectime, 57732864/1000),
        cost(lb, exectime, 57732864/1000),
        cost(me, exectime, 57732864/1000),
        not_fails ).
:- true pred unify_variable(con1, con2)
    + ( cost(ub, exectime, 236268/1000),
        cost(lb, exectime, 236268/1000),
        cost(me, exectime, 236268/1000),
        fails ).
:- true pred unify_variable(int, int)
    + ( cost(ub, exectime, 1477414/1000),
        cost(lb, exectime, 1477414/1000),
        cost(me, exectime, 1477414/1000),
        fails ).
:- true pred unify_variable(lst(1), lst(1))
    + ( cost(ub, exectime, 4665222/1000),
        cost(lb, exectime, 4665222/1000),
        cost(me, exectime, 4665222/1000),
        fails ).
:- true pred unify_variable(atm, atm)
    + ( cost(ub, exectime, 1651726/1000),
        cost(lb, exectime, 1651726/1000),
        cost(me, exectime, 1651726/1000),
        fails ).
:- true pred unify_variable(str, str)
    + ( cost(ub, exectime, 3073296/1000),
        cost(lb, exectime, 3073296/1000),
        cost(me, exectime, 3073296/1000),
        fails ).
