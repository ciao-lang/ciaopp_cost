:- module(utility_res, [
    close_list/1,
    compound/1,
    dic_to_list/2,
    empty_queue/2,
    get_queue/3,
    init_queue/2,
    intersection/3,
    ith_list_element/3,
    list/1,
    member/2,
    noncompound/1,
    nonempty_queue/2,
    noninteger/1,
    nonlist/1,
    nonnumber/1,
    nonsequence/1,
    opened_set_equivalent/2,
    opened_set_inclusion/2,
    opened_set_insertion/2,
    opened_set_member/2,
    opened_set_union/2,
    pop/3,
    push/3,
    set_put_queue/3,
    subterm/2,
    to_keylist/3,
    union/3,
    partition_members/5,
    var_to_ground/2
], [assertions, nortchecks, resources(inferres_decl)]).

:- doc(author, "Pedro L@'{o}pez (lower bounds, CiaoPP integration)").
:- doc(author, "Edison Mera (resources version)").
:- doc(author, "V@'{i}ctor P@'{e}rez").

%
%  This file contains the utility procedures.
%

:- use_module(library(hiordlib), [foldl/4, maplist/2, maplist/3, maplist/4]).
:- use_module(library(dict), [dictionary/1, dic_get/3, dic_lookup/3]).
:- use_module(library(sort), [keylist/1]).

%
%  The following procedure perform arithmetic operations.
%

%
%  Performing the symbolic addition with bottom.
%

:- doc(bug, "This module is incompatible with rtchecks (in inline
    mode) because it have a predicate list/1 and member/2, that
    clashes with the one of same name implemented in the
    libraries. -- EMM").

%
%  The following precedures perform list operations.
%

%
%  Close a partial list.
%
close_list(List) :-
    var(List),
    !,
    List = [].
close_list(List) :-
    nonvar(List),
    List = [_|VList],
    close_list(VList).


%
%  Get the ith element in the list.
%
ith_list_element(_, List, _) :-
    var(List),
    !,
    fail.
ith_list_element(_, List, _) :-
    nonvar(List),
    List == [],
    !,
    fail.
ith_list_element(I, List, Element) :-
    I > 1,
    nonvar(List),
    !,
    List = [_|L],
    I1 is I -1,
    ith_list_element(I1, L, Element).
ith_list_element(1, List, Element) :-
    nonvar(List),
    List = [Element|_].

%
%  The following precedures perform queue operations.
%

%
%  Initialize a queue.
%
init_queue(QHead, QHead).


%
%  Test if a queue is empty.
%
empty_queue(QHead, QTail) :-
    QHead == QTail.

%
%  Test if a queue is nonempty.
%
nonempty_queue(QHead, QTail) :-
    QHead \== QTail.

%
%  Get an element from a queue.
%
get_queue([Pos|QHead], Pos, QHead).

%
%  Put an element into a queue.
%
put_queue([Pos|QTail], Pos, QTail).

%
%  Put a set of elements into a queue.
%
set_put_queue(QTail, List, QTail) :-
    var(List),
    !.
set_put_queue(QTail, List, QTail) :-
    nonvar(List),
    List = [],
    !.
set_put_queue(QTail, List, NTail) :-
    nonvar(List),
    List = [Ele|NList],
    put_queue(QTail, Ele, QTail1),
    set_put_queue(QTail1, NList, NTail).

%
%  The following precedures perform stack operations.
%

%
%  Push an element into a stack.
%
push(Stack, Element, [Element|Stack]).

%
%  Pop an element out of a stack.
%
pop([],              _,       []).
pop([Element|Stack], Element, Stack).

%
%  The following precedures perform set operations.
%

%
%  Test if two opened sets Set1 and Set2 are equivalent.
%
opened_set_equivalent(Set1, Set2) :-
    opened_set_inclusion(Set1, Set2),
    opened_set_inclusion(Set2, Set1).

%
%  Test if opened set Set1 is included in opened set Set2.
%
opened_set_inclusion(Set1, _) :-
    var(Set1).
opened_set_inclusion(Set1, Set2) :-
    nonvar(Set2),
    nonvar(Set1),
    Set1 = [E|S1],
    opened_set_member(Set2, E),
    opened_set_inclusion(S1, Set2).

%
%  Test if E is an element of an opened set Set.
%
opened_set_member(Set, E) :-
    nonvar(Set),
    Set = [E1|S1],
    ( E == E1 ->
        true ;
        opened_set_member(S1, E) ).

%
%  Insert an element into an opened set represented by a non-ordered partial 
%  list.
%
opened_set_insertion(Set, Ele) :-
    var(Set), !,
    Set = [Ele|_].
opened_set_insertion(Set, Ele) :-
    nonvar(Set),
    Set = [Ele1|Set1],
    ( Ele == Ele1 ->
        true ;
        opened_set_insertion(Set1, Ele) ).

%
%  Perform the union of a closed set and an opened set.
%
opened_set_union([],         _).
opened_set_union([Ele|Set1], Set2) :-
    opened_set_insertion(Set2, Ele),
    opened_set_union(Set1, Set2).

%
%  Get the intersection of two sets.
%
intersection([],     _,  []).
intersection([X|S1], S2, S) :-
    ( utility_res:member(S2, X) ->
        S = [X|SList] ;
        S = SList ),
    intersection(S1, S2, SList).

union([],     S,  S).
union([X|S1], S2, S) :-
    ( utility_res:member(S2, X) ->
        S = SList;
        S = [X|SList] ),
    union(S1, S2, SList).

%
%  The following are predicate procedures.
%

%
%  Test if a term is compound.
%
compound(Term) :-
    nonvar(Term),
    functor(Term, _, N),
    N > 0.

%
%  Test if a term is noncompound.
%
noncompound(Term) :-
    var(Term).
noncompound(Term) :-
    atomic(Term).

%
%  Test if a term is noninteger.
%
noninteger(Term) :-
    var(Term).
noninteger(Term) :-
    compound(Term).
noninteger(Term) :-
    atom(Term).
noninteger(Term) :-
    float(Term).

%
%  Test if a term is nonnumber.
%
nonnumber(Term) :-
    var(Term),
    !.
nonnumber(Term) :-
    compound(Term),
    !.
nonnumber(Term) :-
    atom(Term).

%
%  Test if a term is a list.
%
list([]).
list([_|_]).

% TODO: rename!
%
%  Test list membership.
%
member([],    _) :- fail.
member([E|_], Ele) :-
    E == Ele.
member([E|List], Ele) :-
    E \== Ele,
    utility_res:member(List, Ele).

%
%  Test if a term is nonlist.
%
nonlist(Term) :-
    var(Term).
nonlist(Term) :-
    atomic(Term),
    Term \== [].
nonlist(Term) :-
    compound(Term),
    functor(Term, F, N),
    F/N \== '.'/2.

%
%  Test if a term is nonsequence.
%
nonsequence(Term) :-
    var(Term).
nonsequence(Term) :-
    functor(Term, F, N),
    F/N \== ','/2.

%
%  Test if a term is ground.
%
%%      ground( Term ) :-
%%      atomic( Term ).
%% ground( Term ) :-
%%      compound( Term ),
%%      functor( Term, _, N ),
%%      ground( N, Term ).
%% 
%% ground( 0, _ ).
%% ground( N, Term ) :-
%%      N > 0,
%%      arg( N, Term, Arg ),
%%      ground( Arg ),
%%      N1 is N -1,
%%      ground( N1, Term ).

%
%  Test if a term is a subterm of another term.
%
subterm(Term, Term).
subterm(Sub,  Term) :-
    Sub \== Term,
    compound(Term),
    functor(Term, _, N),
    N > 0, % arg/3 requires N>0
    subterm(N, Sub, Term).

:- push_prolog_flag(multi_arity_warnings, off).

subterm(N, Sub, Term) :-
    N > 1,
    N1 is N - 1,
    subterm(N1, Sub, Term).
subterm(N, Sub, Term) :-
    arg(N, Term, Arg),
    subterm(Sub, Arg).

:- pop_prolog_flag(multi_arity_warnings).

% ------------------------------------------------------------------------
%! # Var to Ground

:- pred var_to_ground(L,G)
   %% : ( list(L), gnd(G) )
   %% => ( list(nonvar,L), gnd(G) )
   + ( not_fails, is_det, covered )
   # "Unifies every variable in a list with a given parameter.".

var_to_ground(L,G) :-
    maplist(var_to_ground_(G),L).

var_to_ground_(G,G) :- !.
var_to_ground_(_,_).

% ------------------------------------------------------------------------
%! # Dictionary to Sorted List

:- pred dic_to_list(D, L)
   : ( dictionary(D), var(L) )
   => ( dictionary(D), keylist(L) )
   + ( not_fails, is_det, covered)
   # "Builds a keylist from a dictionary.".

% TODO: Duplicated
dic_to_list(D, L) :-
    dic_to_list_(D, [], L).

dic_to_list_(D, L, L) :- var(D), !.
dic_to_list_(dic(K, V, L, R), L0, L2) :-
    dic_to_list_(L, L0, L1),
    dic_to_list_(R, [K-V|L1], L2).

:- pred list_to_dic(KL, VL, D)
   %% : ( list(L), list(VL), var(D) )
   %% => ( list(L), list(VL), dictionary(D) )
   + ( not_fails, is_det )
   # "Builds a dictionary from a list of keys and a list of values.".

list_to_dic(KL, VL, D) :-
    maplist(list_to_dic_(D), KL, VL).

list_to_dic_(D, K, V) :-
    dic_lookup(D,K,V).

% ------------------------------------------------------------------------
%! # To Keypair

:- pred to_keylist(A, B, Z)
   %% : ( list(A), list(B), var(Z) )
   %% => ( list(A), list(B), keylist(Z) )
   + ( not_fails, is_det, not_covered )
   # "Aggregates elements from each of the lists in a tuple.".

:- pred to_keylist(A, B, Z)
   %% : ( var(A), var(B), keylist(Z) )
   %% => ( list(A), list(B), keylist(Z) )
   + ( not_fails, is_det, covered )
   # "Decouples elements from the list into to lists.".

to_keylist(A, B, K) :-
    maplist(to_keypair, A, B, K).

to_keypair(A, B, A-B).

% ------------------------------------------------------------------------
%! # Partition Members
%

:- pred partition_members(KeyList, ValueList, Keys, Values, NotFound)
   %% : ( list(KeyList), list(ValueList), list(ValueList), list(Keys),
   %% var(Values), var(NotFound) )
   %% => ( list(KeyList), list(ValueList), list(ValueList), list(Keys),
   %% list(Values), list(NotFound) )
   + ( not_fails, is_det )
   # "From a list of keys @var{KeyList}, a list of values
@var{ValueList} and a list of keys to find @var{Keys}, returns the
list of found values @var{Values} and the list of not found keys.".

partition_members(KeyList, ValueList, Keys, Values, NotFound) :-
    list_to_dic(KeyList, ValueList, Dic),
    foldl(partition_member(Dic), Keys, Values-NotFound, []-[]).

partition_member(Dic, Key, [Value|Values]-NotFound, Values-NotFound) :-
    dic_get(Dic, Key, Value), !.
partition_member(_Dic, Key, Values-[Key|NotFound], Values-NotFound).
