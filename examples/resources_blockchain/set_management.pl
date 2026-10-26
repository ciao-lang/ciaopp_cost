:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry code(A,B,C,D):(list(mutez,A),gnd(A),set(mutez,B),gnd(B),var(C),var(D)).
code(A,B,[],C) :-
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    '$list_iter'(A),
    iter__0(A,B,C),
    nil([]),
    '$cons_pair',
    '$storage_diff_set'(B,C,8).
iter__0([],A,A).
iter__0([A|B],C,D) :-
    '$dip',
    '$dup',
    '$dup',
    '$dip',
    set_mem_mutez(A,C,E),
    not(E,F),
    set_update_mutez(F,C,A,G),
    iter__0(B,G,D).
