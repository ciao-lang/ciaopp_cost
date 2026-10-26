:- module(qsort_1, [qsort/2], [assertions,
            resdefs,
            predefres(res_all)]).

:- use_module(library(numlists), [numlist/1]).

:- entry qsort(A, B) : numlist * var.

qsort([X|L], R) :-
    partition(L, X, L1, L2),
    qsort(L2, R2),
    qsort(L1, R1),
    append(R1, [X|R2], R).
qsort([], []).

partition([],    _, [],        []).
partition([E|R], C, [E|Left1], Right) :-
    E < C, !,
    partition(R, C, Left1, Right).
partition([E|R], C, Left, [E|Right1]) :-
    E >= C,
    partition(R, C, Left, Right1).

append([],    X, X).
append([H|X], Y, [H|Z]) :- append(X, Y, Z).
