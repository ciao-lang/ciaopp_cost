:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry code(A,B,C,D,E):(list(mutez,A),gnd(A),list(mutez,B),gnd(B),list(mutez,C),var(D),var(E)).
code(A,B,C,[],D) :-
    '$car',
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    nil([]),
    '$swap',
    '$list_iter'(A),
    iter__0(A,[],B,E,F),
    '$list_iter'(E),
    iter__1(E,F,D),
    nil([]),
    '$cons_pair',
    '$storage_diff_list'(C,D,8).
iter__0([],A,B,A,B).
iter__0([A|B],C,D,E,F) :-
    cons(A,C,[A|C]),
    iter__0(B,[A|C],D,E,F).
iter__1([],A,A).
iter__1([A|B],C,D) :-
    cons(A,C,[A|C]),
    iter__1(B,[A|C],D).
