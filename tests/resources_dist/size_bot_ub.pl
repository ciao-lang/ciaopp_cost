:- module(_, [p/2, upd/3], [assertions, regtypes, nativeprops,
        predefres(res_steps), resdefs]).

% Regression case: an output size that the size analysis cannot
% determine (bot) must be reported as the trivial bound (inf for ub, 0
% for lb), never as bot.
%
%  - p/2, q/2: mutual recursion whose base case is in q/2 only, so the
%    size equations of p/2 have no base case.
%  - upd/3: a record built from a field whose size under the size
%    metric is unknown.
%
% Expected: no size(ub,_,_,bot) (inf instead). Exact values:
% length(S) = length(L) and steps = 2*length(L)+2 for p/2; size(S2) = 3
% and steps = 1 for upd/3 (0 when S1 is not an st/2 record).

:- entry p/2 : list(num) * var.
p(L, S) :- q(L, S).

q([],     []).
q([X|Xs], [X|Zs]) :- p(Xs, Zs).

:- entry upd(S1, A, S2) : ( gnd(S1), num(A), var(S2) ).
upd(st(B, _), A, st(B, A)).
