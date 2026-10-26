:- module(explicit_argument_size_res,
        [
            explicit_output_size/10
        ], [assertions, resources(inferres_decl)]).

% December, 1991

:- doc(author, "Pedro L@'{o}pez (CiaoPP integration)").
:- doc(author, "Edison Mera").
:- doc(author, "Maximiliano Klemen").

:- use_module(resources(size_res/term_size_res),     [general_term_size/10]).
:- use_module(resources(dependency_res/position_res),
        [new_pos/3, gen_clause_pos/2, pos_t/1]).

:- pred explicit_output_size/10 + (not_fails, is_det) #
    "Compute the explicit size of a head output.".
explicit_output_size(Measure, Approx, ClausePPKey, Key, BT, ST, Adg, Gvars,
        Term, Size) :-
    gen_clause_pos(Adg, PosSet),
    general_term_size(Measure, Approx, ClausePPKey, Key, BT, ST, Gvars,
        PosSet, Term, Size).
