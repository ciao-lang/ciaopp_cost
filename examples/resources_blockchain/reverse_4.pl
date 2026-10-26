:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry code(A,B,C,D):(list(int,A),list(int,B),var(C),var(D)).
code(A,B,[],C) :-
    '$car',
    nil([]),
    '$swap',
    '$list_iter'(A),
    iter__0(A,[],C),
    nil([]),
    '$cons_pair',
    '$storage_diff_top'(B,C).
iter__0([],A,A).
iter__0([A|B],C,D) :-
    cons(A,C,[A|C]),
    iter__0(B,[A|C],D).
