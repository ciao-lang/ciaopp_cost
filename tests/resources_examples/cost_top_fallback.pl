:- module(_, [t/1, len/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: the cost of t/1 is steps(w(X mod 7))+1, which the
% analysis cannot express ('mod' is not supported in closed forms). It
% must then give t/1 the trivial bounds (ub inf, lb 0), and still
% analyze the rest of the module in both passes.
%
% Expected: t/1: ub inf, lb 0. len/2: steps = length(L)+1 (ub and lb),
% int(N) = length(L).

:- entry t(X) : ( int(X), ground(X) ).
t(X) :- N is X mod 7, w(N).

:- impl_defined(w/1).
:- trust pred w(N) : num(N)
   + ( not_fails, is_det, cost(ub, steps, int(N)+1), cost(lb, steps, int(N)+1) ).

% Unrelated to t/1.
:- entry len(L, N) : ( list(L), ground(L), var(N) ).
len([],    0).
len([_|T], N) :- len(T, N0), N is N0+1.
