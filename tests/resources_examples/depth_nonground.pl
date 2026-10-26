:- module(_, [p/2, q/2, r/2, s/3], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: sizes under the depth metric of terms that are not
% ground. The depth of a term with variables depends on the depth of
% the terms bound to them (before, the variable subterms were ignored,
% e.g., the depth of f(X,a) was 1; and for a term with one argument,
% f(X), the analysis failed without any message).
%
% Expected: depth(T) = depth(X)+1 for q/2 and r/2 (exact); steps ub
% depth(T)+1 and int(N) = depth(T)-1 for p/2 (which fails for
% depth(T) = 0). For s/3 the depth of T is max(depth(X),depth(Y))+2:
% its ub is depth(X)+depth(Y)+3 (the maximum is approximated by the
% sum) and its lb depth(Y)+2.

:- trust comp p(T, N) + size_metric(T, depth).
:- trust comp d(T, N) + size_metric(T, depth).
:- trust comp q(X, T) + ( size_metric(X, depth), size_metric(T, depth) ).
:- trust comp r(X, T) + ( size_metric(X, depth), size_metric(T, depth) ).
:- trust comp s(X, Y, T)
   + ( size_metric(X, depth), size_metric(Y, depth), size_metric(T, depth) ).

:- entry p(T, N) : ( gnd(T), var(N) ).
p(f(X, a), N) :- d(X, N).

d(b, 0).
d(f(X), N) :- d(X, N1), N is N1+1.

:- entry q(X, T) : ( gnd(X), var(T) ).
q(X, f(X, a)).

:- entry r(X, T) : ( gnd(X), var(T) ).
r(X, f(X)).

:- entry s(X, Y, T) : ( gnd(X), gnd(Y), var(T) ).
s(X, Y, g(h(X), h(Y), c)).
