:- module(color_res, [], [assertions]).

:- doc(author, "Edison Mera").

:- reexport(resources(color_res/disequality_res), [binary_disequality/4]).
:- reexport(resources(color_res/gcp_res),         [gcp/4]).
