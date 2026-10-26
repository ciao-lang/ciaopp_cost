:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry(code(A,B,C,D,E):(list(mutez,A),list(mutez,B),list(mutez,C),var(D),var(E))).
code(A,B,C,D,E) :-
    '$car',
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    nil(F),
    '$swap',
    iter__0(A,[F,B],[G,H]),
    iter__1(A,[H],[E]),
    nil(D),
    '$cons_pair'.
iter__0([],[A,B],[A,B]) :-
    '$iter_end'.
iter__0([A|B],[C,D],[E,F]) :-
    '$iter',
    cons(A,C,G),
    iter__0(B,[G,D],[E,F]).
iter__1([],[A],[A]) :-
    '$iter_end'.
iter__1([A|B],[C],[D]) :-
    '$iter',
    cons(A,C,E),
    iter__1(B,[E],[D]).
