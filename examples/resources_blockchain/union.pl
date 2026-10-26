:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry code(A,B,C,D,E):(set(mutez,A),gnd(A),set(mutez,B),gnd(B),set(mutez,C),var(D),var(E)).
code(A,B,C,[],D) :-
    '$car',
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    '$set_iter'(A),
    iter__0(A,B,D),
    nil([]),
    '$cons_pair',
    '$storage_diff_set'(C,D,8).
iter__0([],A,A).
iter__0([A|B],C,D) :-
    '$const'(true),
    '$swap',
    set_insert_mutez(C,A,E),
    iter__0(B,E,D).
