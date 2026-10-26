:- module(rescostfunc, [expand_cf/3, compact_cf/3, compound_size/3,
            compact_size/3],
        [assertions, nativeprops, dcg]).

:- use_module(library(hiordlib), [foldl/5, maplist/3]).
:- use_module(library(lists)).
:- use_module(library(sort)).

:- use_module(resources(algebraic_res/arith_expr_res), [decomp_arith_expr/4]).

expand_cf(N,  [], N) :- num(N), !.
expand_cf(CF, IF, CFN) :-
    normalize_cf(E0, CF, CFN, E0, []),
    sort(E0, E1),
    maplist(m_to_goal, E1, IF).

compact_size(length(A, V),    V, length(A)) :- !.
compact_size(term_size(A, V), V, size(A)) :- !.
compact_size(A=V,             V, int(A)) :- !.
compact_size(G,               V, E) :-
    G =.. [F|A1],
    append(A, [V], A1),
    E =.. [F|A].

:- test compact_cf(ExprV, IF, Expr)
    : (ExprV=log(X), IF=[length(A, X)])
    => (Expr = log(length(X))) + (is_det, not_fails).

compact_cf(ExprV, IF, Expr) :-
    compact_cf_(IF, ExprV, Expr).

compact_cf_(IF, ExprV, Expr) :-
    member(G, IF),
    compact_size(G, ExprV1, Expr),
    ExprV == ExprV1,
    !.
compact_cf_(G, sum(X, IniV, EndV, ExprV), sum(Counter, Ini, End, Expr)) :- !,
    compact_cf_(G, Ini, IniV),
    compact_cf_(G, End, EndV),
    Counter = '$'(_N, X),
    compact_cf_([Counter|G], Expr, ExprV).
compact_cf_(G, sin(XV), sin(X)) :- !,
    compact_cf_(G, XV, X).
compact_cf_(cos(XV), cos(X), G) :- !,
    compact_cf_(G, XV, X).
compact_cf_(_, 0.Inf, inf) :- !.
compact_cf_(_, Num, Num) :- num(Num), !.
compact_cf_(G, ExprV, Expr) :-
    decomp_arith_expr(ExprV, Expr, Args0, Args1),
    maplist(compact_cf_(G), Args0, Args1).

m_to_goal(m(E, V), G) :- compound_size(E, V, G).

compound_size(length(A), V, length(A, V)) :- !.
compound_size(size(A),   V, term_size(A, V)) :- !.
compound_size(int(A),    V, A = V) :- !.
compound_size(E,         V, G) :-
    E =.. [F|A],
    append(A, [V], A1),
    G =.. [F|A1].

normalize_cf(_, Expr, ExprV) --> {var(Expr)}, !,
    {Expr = ExprV}.
normalize_cf(G, sum(Counter, Ini, End, Expr), sum(X, IniV, EndV, ExprV)) --> !,
    normalize_cf(G, Ini, IniV),
    normalize_cf(G, End, EndV),
    normalize_cf([m(Counter, X)|G], Expr, ExprV).
normalize_cf(G, sin(X), sin(XV)) --> !,
    normalize_cf(G, X, XV).
normalize_cf(G, cos(X), cos(XV)) --> !,
    normalize_cf(G, X, XV).
normalize_cf(_, inf, 0.Inf) --> !, [].
normalize_cf(_, Num, Num) --> {num(Num)}, !, [].
normalize_cf(G, Expr, ExprV) -->
    { decomp_arith_expr(Expr, ExprV, Args0, Args1) },
    foldl(normalize_cf(G), Args0, Args1).
normalize_cf(G, Term, X) -->
    {
        element(m(E, V), G),
        E==Term ->
        X = V
    }
    ;
        [m(Term, X)].

element(_, L) :-
    var(L),
    !,
    fail.
element(X, [Y|_]) :-
    X = Y.
element(X, [_|L]) :-
    element(X, L).
