:- module(_, [color_map/5], [assertions, regtypes, nativeprops,
            resdefs,
            predefres(res_steps), predefres(res_all)]).

:- entry color_map/5 : var * var * var * var * var.

:- resource compound0.

:- compound_resource(compound0, steps+2*vounif).

:- resource compound1.

:- compound_resource(compound1, compound0/nargs).

color_map(A, B, C, D, E) :-
    color(A), color(B), color(C), color(D), color(E),
    legal_coloring(A, B, C, D, E).

legal_coloring(A, B, C, D, E) :-
    A \== B,
    A \== C,
    A \== D,
    A \== E,
    c(B, C, D),
    C \== E.

c(X, Y, Z) :-
    X \== Y,
    X \== Z.

:- regtype color/1.

color(blue).
color(green).
color(orange).
color(red).
color(yellow).
