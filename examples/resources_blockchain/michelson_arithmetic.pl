:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry code(A,B,C,D):(int(A),int(B),var(C),var(D)).
code(A,B,[],C) :-
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    '$dup',
    mul(A,A,D),
    '$dip',
    '$const'(2),
    mul(2,B,E),
    add(D,E,F),
    '$const'(1),
    add(1,F,C),
    nil([]),
    '$cons_pair',
    '$storage_diff_int'(B,C).
