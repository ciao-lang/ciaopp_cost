:- module(_, [q/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: the size of the output of q/2 follows the
% recurrence S(n) = S(n-1)*S(n-1), S(0) = 2, in which the recursive
% call is squared. The analysis cannot solve it, so the size must be
% the trivial one (ub inf, lb 0), and the cost of q/2 must still be
% analyzed (before, the analysis failed without any message when
% multiplying the two equal calls, and no predicate of the module got
% any bound).
%
% Expected: int(M) ub inf and lb 0 (it is 2**(2**length(L)));
% steps = 2*2**length(L)-1 (ub and lb, exact).

:- entry q(L, M) : ( list(num, L), var(M) ).
q([], 2).
q([_|T], M) :- q(T, A), q(T, B), M is A*B.
