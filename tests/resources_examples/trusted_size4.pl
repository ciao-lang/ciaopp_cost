:- module(_, [m3/2, m4/2, m5/2], [assertions, nativeprops, resdefs,
        predefres(res_steps)]).

% Regression case: the size of an output given in a trust in the form
% size(Approx, Measure, Var, Size), the form in which the analysis
% prints sizes. It was ignored ("Undefined size" warning), so the cost
% of len/2 on the output was unknown (upper bound inf).
%
%  - m3/2: the size given as size/3 (as before).
%  - m4/2: the same size given as size/4, with the measure of the
%    output (length).
%  - m5/2: size/4 with another measure (size): it is not comparable
%    with the measure of the output, and is still ignored.
%
% Expected: m4/2 gets the bounds of m3/2: length(A)+3 steps and
% length(A) as the size of R; m5/2 keeps the upper bound inf.

:- entry m3(A, R) : (list(int, A), var(R)).
:- entry m4(A, R) : (list(int, A), var(R)).
:- entry m5(A, R) : (list(int, A), var(R)).

:- impl_defined([e3/2, e4/2, e5/2]).

:- trust pred e3(A, B) : (list(int, A), var(B))
   => (list(int, B), size(ub, B, length(A)), size(lb, B, length(A)))
   + (not_fails, is_det, cost(ub, steps, 1), cost(lb, steps, 1)).

:- trust pred e4(A, B) : (list(int, A), var(B))
   => (list(int, B), size(ub, length, B, length(A)),
       size(lb, length, B, length(A)))
   + (not_fails, is_det, cost(ub, steps, 1), cost(lb, steps, 1)).

:- trust pred e5(A, B) : (list(int, A), var(B))
   => (list(int, B), size(ub, size, B, length(A)),
       size(lb, size, B, length(A)))
   + (not_fails, is_det, cost(ub, steps, 1), cost(lb, steps, 1)).

m3(A, R) :- e3(A, B), len(B, R).
m4(A, R) :- e4(A, B), len(B, R).
m5(A, R) :- e5(A, B), len(B, R).

len([], 0).
len([_|L], N) :- len(L, N0), N is N0+1.
