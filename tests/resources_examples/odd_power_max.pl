:- module(_, [p/2], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: the cost of the first clause of p/2 is
% (int(X)-5)**3+202 and the cost of the second one is 202. An odd power
% of an expression that can be negative, as (int(X)-5)**3 for X < 5,
% must not be taken as positive when computing the maximum of both
% costs (before, the steps ub was (int(X)-5)**3+202, which is 77 for
% p(b,0), that takes 202 steps).
%
% Expected: a steps ub that is not below 202 nor below
% (int(X)-5)**3+202 (the maximum is approximated by a sum:
% (int(X)-5)**3+404). The lb is 0, since p/2 can fail.

:- entry p(K, X) : ( atm(K), nnegint(X) ).
p(a, X) :- Y is (X-5)**3 + 200, w(Y).
p(b, _) :- w(200).

:- impl_defined(w/1).
:- trust pred w(N) : num(N)
   + ( not_fails, is_det, cost(ub, steps, int(N)+1), cost(lb, steps, int(N)+1) ).
