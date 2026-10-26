:-module(A,[],[resdefs,ciaopp_examples(resources_blockchain/carthage)]).
:-entry code(A,B,C,D,E,F,G,H):(string(A),list(string,B),list(string,C),string(D),var(E),var(F),var(G),var(H)).
code(A,B,C,D,[],E,F,G) :-
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    '$car',
    '$dup',
    '$car',
    '$dip',
    '$cdr',
    '$dup',
    '$const'([71,69,84]),
    compare_string([71,69,84],A,H),
    eq(H,I),
    '$if',
    if__0(I,[71,69,84],A,A,B,C,G,E,F),
    '$dip',
    '$cons_pair',
    '$swap',
    '$cons_pair',
    nil([]),
    '$cons_pair',
    '$storage_diff_top'(B,E),
    '$storage_diff_top'(C,F),
    '$storage_diff_string'(D,G).
if__0(true,A,B,C,D,E,F,G,H) :-
    A==B,
    '$drop'(C),
    '$if_cons',
    if_cons__1(D,E,F,G,H).
if__0(false,A,B,C,D,E,[],F,G) :-
    A\==B,
    '$dup',
    '$const'([76,69,70,84]),
    compare_string([76,69,70,84],C,H),
    eq(H,I),
    '$if',
    if__2(I,[76,69,70,84],C,C,D,E,F,G),
    '$const'([]).
%% if_cons__1([],A,B,C,D) :-
%%     '$const'('()'),
%%     failwith('()').
if_cons__1([A|B],C,A,B,C).
if__2(true,A,B,C,D,E,F,[G|H]) :-
    A==B,
    '$drop'(C),
    '$if_cons',
    if_cons__3(D,E,F,[G|H]).
if__2(false,A,B,C,D,E,F,G) :-
    A\==B,
    '$dup',
    '$const'([82,73,71,72,84]),
    compare_string([82,73,71,72,84],C,H),
    eq(H,I),
    '$if',
    if__4(I,[82,73,71,72,84],C,C,D,E,F,G).
%% if_cons__3([],A,B,C) :-
%%     '$const'('()'),
%%     failwith('()').
if_cons__3([A|B],C,B,[A|C]) :-
    '$swap',
    '$dip',
    cons(A,C,[A|C]).
if__4(true,A,B,C,D,E,[F|D],G) :-
    A==B,
    '$drop'(C),
    '$dip',
    '$if_cons',
    if_cons__5(E,F,G),
    '$swap',
    cons(F,D,[F|D]).
if__4(false,A,B,C,D,E,[C|D],E) :-
    A\==B,
    cons(C,D,[C|D]).
%% if_cons__5([],A,B) :-
%%     '$const'('()'),
%%     failwith('()').
if_cons__5([A|B],A,B).
