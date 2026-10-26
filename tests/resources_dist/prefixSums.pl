:- module(_, [prefixSum/2], [assertions,regtypes,nativeprops,predefres(res_steps),
                             resdefs]).

:- doc(title, "Sum of prefixes of a list of numbers").
:- doc(author, "Maximiliano Klemen").

:- doc(module,"
    For a given list [a_1,...,a_n], where a_i is a term of type num,
    prefixSum returns [s_1,...,s_n], where s_i is a_1+...+a_i.  
  ").

:- use_module(library(numlists), [numlist/1]).

:- entry prefixSum/2:numlist*var.
prefixSum([],[]).
prefixSum([X|L],[X|LL]):-
    prefixSum(L,TLL),
    add(X,TLL,LL).

add(_,[],[]).
add(X,[T|L],[TT|LL]):-
    TT is X + T,
    add(X,L,LL).
