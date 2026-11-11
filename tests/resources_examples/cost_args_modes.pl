:- module(_, [p/1], [assertions, nativeprops, regtypes, resdefs,
        predefres(res_steps)]).

% Regression case: modes given with cost_args in a trust. The mode
% directive that it adds to the clause list made analyze(resources)
% answer no without any message.

:- entry p(X) : (list(X), ground(X)).
:- trust comp p/1 + cost_args([+]).

p([]).
p([_|T]) :- p(T).
