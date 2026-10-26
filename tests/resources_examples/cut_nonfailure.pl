:- module(_, [commit_fail/1, after_cut/1, test_after_cut/1,
        covered_before/1, before_cut/2, out_after_cut/2],
    [assertions, regtypes, nativeprops, predefres(res_steps), resdefs]).

% Non-failure (nfg) of predicates with a cut. A clause that commits
% with a cut and then may fail discards the clauses after it, so only
% the non-failing clauses before it can be used to prove non-failure.

:- regtype ab/1.
ab(a).
ab(b).

% Fails for a: the first clause commits and fails.
:- entry commit_fail(X) : ab(X).
commit_fail(a) :- !, fail.
commit_fail(_).

% Fails for b: the literal after the cut fails.
:- entry after_cut(X) : ab(X).
after_cut(X) :- ab(X), !, r(X).
after_cut(_).

r(a).

% Fails for b: a test on an input after the cut.
:- entry test_after_cut(X) : ab(X).
test_after_cut(X) :- !, X = a.
test_after_cut(_).

% Does not fail: the first clause covers and does not fail, so the
% clause that commits and may fail is only reached on backtracking.
:- entry covered_before(X) : ab(X).
covered_before(_).
covered_before(X) :- !, r(X).

% Does not fail: the literal that may fail is before the cut.
:- entry before_cut(X, Y) : ( ab(X), var(Y) ).
before_cut(X, Y) :- r(X), !, Y = 1.
before_cut(_, 2).

% Does not fail: the unification after the cut binds an output.
:- entry out_after_cut(X, Y) : ( ab(X), var(Y) ).
out_after_cut(a, Y) :- !, Y = 1.
out_after_cut(_, 2).
