:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry code(A,B,C,D):(mutez(A),list(mutez,B),var(C),var(D)).
code(A,B,[],C) :-
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    '$swap',
    '$list_map'(B),
    map__0(B,C,A,D),
    '$dip',
    '$drop'(D),
    nil([]),
    '$cons_pair',
    '$storage_diff_list'(B,C,8).
map__0([],[],A,A).
map__0([A|B],[C|D],E,F) :-
    '$dip',
    '$dup',
    '$swap',
    add_tez(E,A,C),
    map__0(B,D,E,F).
