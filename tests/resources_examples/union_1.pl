:- module(_, [union/3], [assertions, resdefs,
                         ciaopp_tests(resources_examples/insert_model),
                         predefres(res_steps), predefres(res_all)]).

:- entry union(Xs, Ys, Zs) : ( list(num,Xs), list(num,Ys), var(Zs) ).

union([], Ys, Ys).
union([X|Xs], Ys0, Zs) :-
    insert_(Ys0, X, Ys1),
    union(Xs, Ys1, Zs).
