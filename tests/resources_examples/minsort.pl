:- module(_, [minsort/2], [assertions,regtypes,nativeprops,predefres(res_steps),
                           resdefs]).

:- use_module(library(numlists), [numlist/1]).

:- entry minsort/2 : numlist * var.

minsort(L,S) :-
    findMin(L,M),
    minsort_aux(M,S).

minsort_aux([],[]).
minsort_aux([X|Xs],[X|Zs]) :-
    minsort(Xs,Zs).

findMin([],[]).
findMin([X|Xs],Zs) :-
    findMin(Xs,Ys),
    findMin_aux(X,Ys,Zs).

findMin_aux(X,[],[X]).
findMin_aux(X,[Y|Ys],[X,Y|Ys]) :- X < Y.
findMin_aux(X,[Y|Ys],[Y,X|Ys]) :- X >= Y.
