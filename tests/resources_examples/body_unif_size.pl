:- module(_, [top/2, top2/2, top3/3, mid/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: sizes of variables that are defined by a unification
% in the body.
%
% p/3 defines its output R through a body unification (R = X). The size
% of R must be given in terms of the input sizes of p/3 (2*length(L)),
% not as the body position of X in the clause of p/3, which the callers
% of p/3 would read as one of their own argument positions (the third
% argument of their first literal).
%
% Expected (exact): length(R) = 2*length(L) for p/3 and top/2;
% int(N) = 2*length(L) and steps = 3*length(L)+4 for top2/2 and top3/3.

:- entry top(L, R) : ( list(num, L), var(R) ).
top(L, R) :- p(L, R, []).

:- entry top2(L, N) : ( list(num, L), var(N) ).
top2(L, N) :- p(L, R, []), len(R, N).

:- entry top3(L, K, N) : ( list(num, L), list(num, K), var(N) ).
top3(L, K, N) :- p(L, R, K), len(R, N).

p(L, R, _K) :- app(L, L, X), R = X.

% In mid/2 the unification is in the middle of the body, and the
% variable that it defines (L) is an input of a later literal. The size
% of L must be given in terms of the input sizes of mid/2 (length(L0)),
% not as the body position of L1.
%
% Expected (exact): length(X) = 2*length(L0) and
% steps = 0.5*length(L0)**2+2.5*length(L0)+3.

:- entry mid(L0, X) : ( list(num, L0), var(X) ).
mid(L0, X) :- nrev(L0, L1), L1 = L, app(L, L, X).

nrev([], []).
nrev([H|T], R) :- nrev(T, R0), app(R0, [H], R).

app([], L, L).
app([H|T], L, [H|R]) :- app(T, L, R).

len([], 0).
len([_|T], N) :- len(T, M), N is M+1.
