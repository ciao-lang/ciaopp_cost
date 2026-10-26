:- module(_, [msplit/3], [assertions,regtypes,nativeprops,predefres(res_steps),
                          resdefs]).

:- use_module(library(numlists), [numlist/1]).

:- entry msplit/3:numlist*var*var.
msplit([],[],[]).
msplit([X],[X],[]).
msplit([X,Y|R],[X|R1],[Y|R2]) :-
    msplit(R,R1,R2).

