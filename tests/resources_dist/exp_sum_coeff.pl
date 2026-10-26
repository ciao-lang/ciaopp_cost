:- module(_, [p/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: the cost of p/2 follows the recurrence
% C(n) = 2*C(n-1) + length(K)**2 + 2*length(K) + 2, whose solution has
% the sum of 2**(n-j) * length(K)**2 for j in 1..n. The factor
% length(K)**2 (an exp item with a constant exponent) must be kept as
% coefficient of the geometric sum.
%
% Expected (exact, ub and lb):
% steps = (length(K)**2+2*length(K)+3) * 2**length(T)
%         - length(K)**2 - 2*length(K) - 2

:- entry p(T, K) : ( list(num, T), list(num, K) ).
p([], _).
p([_|T], K) :- q(K, K), p(T, K), p(T, K).

q([], _).
q([_|T], K) :- s(K), q(T, K).

s([]).
s([_|T]) :- s(T).
