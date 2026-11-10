:- module(_, [lp/1, ll/1], [assertions, nativeprops, predefres(res_steps)]).

% Regression case: base clauses selected by a body test (K =:= 0, L == []).
% Such a clause gets a constant input size from its test, but its head
% unifies with any input, so it is entered at every size and fails at its
% test: its failure cost belongs to the recurrence of the other clause.
% lp(K) costs 2*K+2 and ll(L) 2*length(L)+1.

:- entry lp(K) : (nnegint(K), ground(K)).
lp(K) :- K =:= 0.
lp(K) :- K > 0, K1 is K-1, lp(K1).

:- entry ll(L) : (list(L), ground(L)).
ll(L) :- L == [].
ll([_|T]) :- ll(T).
