:- module(builtin_res,
        [
            legal_pred_arg/1,
            second_order_predicate/1,
            second_order_predicate_pred_arg/2,
            second_order_predicate_pred_num/3,
            find_entry_trusted_field/6,
            find_point_trusted_field/10
        ],
        [assertions, hiord, resources(inferres_decl), datafacts]).

:- use_module(engine(messages_basic), [message/2]).
:- use_module(library(hiordlib), [filter/3, foldl/4, maplist/2, maplist/3]).
:- use_module(library(terms_vars)).
:- use_module(library(messages)).
:- use_module(library(aggregates)).
:- use_module(library(lists), [length/2, member/2]).
:- use_module(library(llists)).
:- use_module(library(sort)).
:- use_module(library(dict), [dic_lookup/4, dic_replace/4]).
:- use_module(ciaopp(plai/domains)).
:- use_module(library(assertions/assrt_lib), [assertion_body/7]).
:- use_module(ciaopp(frontend_driver), [entry_assertion/3]).
:- use_module(library(compiler/p_unit/p_unit_db)).
:- use_module(library(compiler/p_unit), [prop_to_native/2, type_of_goal/2]).
:- use_module(library(compiler/p_unit/program_keys), [get_predkey/3, predkey_from_sg/2]).
:- use_module(ciaopp(infer/infer_db),           [inferred/3, domain/1]).
:- use_module(ciaopp(infer/infer_dom),          [knows_of/2]).
:- use_module(ciaopp(infer/gather_modes),       [vartypes_to_modes/2]).
:- use_module(ciaopp(infer/gather_modes_basic), [translate_to_modes/2, get_metric/2]).
:- use_module(ciaopp(infer)).
:- use_module(resources(resources_basic)).
:- use_module(resources(top_res/utility_res), [dic_to_list/2, to_keylist/3]).
:- use_module(library(resdefs/rescostfunc),   [compact_cf/3]).
:- use_module(resources(size_res/clause_res), [number_of_literals/3]).

%  December, 1991
:- doc(author, "Edison Mera").
:- doc(author, "Pedro L@'{o}pez (lower bounds, CiaoPP integration)").
:- doc(author, "V@'{i}ctor P@'{e}rez").

:- doc(module, "This file contains the procedures for obtain cost
    properties of builtin and library predicates.").

get_mode(_, 0, []) :- !.
get_mode(F, A, Mode) :-
    get_predkey(F, A, PKey),
    current_fact(inferred(modes, PKey, mode(F, A, Info)), _),
    !,
    translate_to_modes(Info, Mode).
get_mode(F, A, Mode) :-
    get_predkey(F, A, PKey),
    inferred(vartypes, PKey, Vartypes),
    !,
    vartypes_to_modes(Vartypes, Mode).
get_mode(_, _, _) :- !.

get_measure(Pred, Succ, Comp, Measure) :-
    copy_term([Pred, Succ, Comp], [Pred0, Succ0, Comp0]),
    get_measure_(Pred0, Succ0, Comp0, Measure).

get_metric_measure(Pred, Comp, Measure) :-
    copy_term([Pred, Comp], [Pred0, Comp0]),
    Pred0 =.. [_|Measure],
    match_size_metric(Comp0, Pred0),
    !.

% The trusted size metrics take precedence; the other arguments get the
% measures given by their types (computed before the metrics are set, as
% type2measure/3 gives a measure to every argument).
get_measure_(Pred, SuccType, Comp, Measure) :-
    ( type2measure(Pred, SuccType, TypeMeasure) -> true ; true ),
    Pred =.. [_|Measure],
    match_size_metric(Comp, Pred),
    fill_unbound_measures(Measure, TypeMeasure),
    !.

fill_unbound_measures(_, TypeMeasure) :-
    var(TypeMeasure),
    !.
fill_unbound_measures([], []).
fill_unbound_measures([M|Ms], [T|Ts]) :-
    ( var(M) -> M = T ; true ),
    fill_unbound_measures(Ms, Ts).

:- meta_predicate find_trusted_field(?, ?, ?, ?, ?, pred(4), ?).
find_trusted_field(mode, _, _, F/A, _, ApplicableTrust, Mode) :-
    functor(Pred, F, A),
    ApplicableTrust(mode, _, Pred, Mode).
find_trusted_field(measure, _, _, F/A, _, ApplicableTrust, Measure) :-
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp,    Pred, Comp),
    applicable_trusts(ApplicableTrust, regtypes, success, Pred, Succ),
    ( Succ == [] ->
        % Without types, only the trusted size metrics are known. The other
        % measures are left unbound, to be completed by literal_property/10.
        get_metric_measure(Pred, Comp, Measure)
    ; get_measure(Pred, Succ, Comp, Measure)
    ).
find_trusted_field(det, _, _, F/A, Approx, ApplicableTrust, Det) :-
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp, Pred, Comp),
    approx_to_bound(Approx, Bound),
    compinfo_to_det(Bound, Comp, Det).
find_trusted_field(relation, _, _, F/A, _, ApplicableTrust, Rel) :-
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp, Pred, Comp),
    compinfo_to_rel(Comp, Rel).
find_trusted_field(size, _, _, F/A, Approx, ApplicableTrust, Size) :-
    functor(Mode0, F, A),
    ApplicableTrust(mode, _, Mode0, Mode),
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp,    Pred, Comp),
    applicable_trusts(ApplicableTrust, regtypes, success, Pred, Succ),
    get_measure(Pred, Succ, Comp, Measure),
    succinfo_to_size(Pred, Approx, Succ, Mode, Measure, Size),
    builtin_sizes(Pred, Approx, Mode, Measure, Size).
find_trusted_field(resources(Resources), _BT, _ST, F/A, Approx, ApplicableTrust,
        [Cost]) :-
    functor(Mode0, F, A),
    ApplicableTrust(mode, _, Mode0, Mode),
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp,    Pred, Comp),
    applicable_trusts(ApplicableTrust, regtypes, success, Pred, Succ),
    get_measure(Pred, Succ, Comp, Measure),
    compinfo_to_cost(Pred, Approx, Comp, Mode, Measure, Resources, Cost).
find_trusted_field(nf, _, _, F/A, _, ApplicableTrust, NF) :-
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp, Pred, Comp),
    compinfo_to_nf(Comp, NF).
find_trusted_field(cover, _, _, F/A, _, ApplicableTrust, Cover) :-
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp, Pred, Comp),
    compinfo_to_cover(Comp, Cover).
find_trusted_field(test_type, _, _, F/A, _, ApplicableTrust, TestType) :-
    functor(Pred, F, A),
    applicable_trusts(ApplicableTrust, regtypes, comp, Pred, Comp),
    compinfo_to_test_type(Comp, TestType).

map_prop(Pred, Pred-Prop0, Prop0).

:- meta_predicate applicable_trusts(pred(4), ?, ?, ?, ?).
applicable_trusts(ApplicableTrust, TypeProp, TypeAssr, Pred, Prop) :-
    findall(Pred-Prop0, ApplicableTrust(TypeProp, TypeAssr, Pred, Prop0),
        Prop1),
    maplist(map_prop(Pred), Prop1, Prop2),
    flatten(Prop2, Prop3),
    sort(Prop3, Prop).

get_assertion_prop(call, Pred, Body, Call, Call) :-
    assertion_body(Pred, _, Call, _, _, _, Body).
get_assertion_prop(comp, Pred, Body, Call, Comp) :-
    assertion_body(Pred, _, Call, _, Comp, _, Body).
get_assertion_prop(success, Pred, Body, Call, Succ) :-
    assertion_body(Pred, _, Call, Succ, _, _, Body).

usable_status(true).
usable_status(trust).

applicable_entry_trust(mode, _, Pred, Mode) :-
    functor(Pred, F, A),
    get_mode(F, A, Mode),
    !.
applicable_entry_trust(regtypes, success, Pred, Prop) :-
    get_regtypes(Pred, _, Prop).
applicable_entry_trust(PropType, TypeAssr, Pred, Prop) :-
    ( knows_of(PropType, TypeAn), domain(TypeAn) -> true
    ; warning_message(
       "No ~w information available for ~w: run an analysis (or add assertions) providing this info prior to resource analysis.",
       [PropType,Pred]) ),
    functor(Pred, F, A),
    (
        A == 0 -> ECall = []
    ;
        entry_assertion(Pred, ECall, _) -> true
    ;
        get_predkey(F, A, PKey),
        get_info(regtypes, pred, PKey, Pred, (ECall, _))
    ),
    Pred =.. [_|Vars],
    info_to_asub(TypeAn, perfect, ECall, Vars, Entry, _, no), % TODO:[new-resources] unbound Sg!
    get_prop_assr_value(TypeAssr, Pred, Call, Prop),
    info_to_asub(TypeAn, perfect, Call, Vars, CallASub, _, no), % TODO:[new-resources] unbound Sg!
    less_or_equal(TypeAn, Entry, CallASub).

get_prop_assr_value(TypeAssr, Pred, Call, Prop) :-
    usable_status(Status),
    assertion_read(Pred, _, Status, TypeAssr, Body, _, _, _, _),
    get_assertion_prop(TypeAssr, Pred, Body, Call, Prop).

get_regtypes(Pred, Call, Succ) :-
    predkey_from_sg(Pred, PKey),
    get_info(regtypes, pred, PKey, Pred, (Call, Succ)).

get_prop_value(regtypes, success, Pred, Call, Prop) :-
    get_regtypes(Pred, Call, Prop).
get_prop_value(regtypes, TypeAssr, Pred, Call, Prop) :-
    get_prop_assr_value(TypeAssr, Pred, Call, Prop).

find_entry_trusted_field(PropName, BT, ST, PredName, Approx, Prop) :-
    find_trusted_field(PropName, BT, ST, PredName, Approx,
        applicable_entry_trust, Prop).

% This looks like a kludge: perhaps instead of use the
% find_entry_trusted_field when PPKey=noinfo, we have to use
% the predicate call_to_entry in the head of the clause that
% implements the literal being analyzed -- EMM

nokey(nokey).
nokey(noinfo).

find_point_trusted_field(PropName, BT, ST, _, _, PPKey, _, PredName, Approx,
        Prop) :-
    nokey(PPKey),
    !,
    find_entry_trusted_field(PropName, BT, ST, PredName, Approx, Prop).
find_point_trusted_field(PropName, BT, ST, Lit, Vars, PPKey, PPKey1, PredName,
        Approx, Prop) :-
    find_trusted_field(PropName, BT, ST, PredName, Approx,
        applicable_point_trust(PPKey, PPKey1, Lit, Vars), Prop).

ground_info_to_mode(PredPPKey, VG, VG2) :-
    ground_info_to_mode_(VG, PredPPKey, VG2).

ground_info_to_mode_((+) /g, _,         _/g) :- !.
ground_info_to_mode_(V/g,    PredPPKey, _/Gn) :- !,
    warn_info_to_mode(V, PredPPKey, g, Gn),
    V = (+).
ground_info_to_mode_((+) /nf, _,         _/nf) :- !.
ground_info_to_mode_((-) /nf, _,         _/g) :- !.
ground_info_to_mode_((+) /nf, _,         _/nf) :- !.
ground_info_to_mode_(V /nf,   PredPPKey, _/f) :- !,
    warn_info_to_mode(V, PredPPKey, nf, f),
    V = (+).
ground_info_to_mode_((-) /f, _,         _/g) :- !.
ground_info_to_mode_((-) /f, _,         _/nf) :- !.
ground_info_to_mode_(V /Gn1, PredPPKey, _/Gn2) :-
    warn_info_to_mode(V, PredPPKey, Gn1, Gn2),
    V = (?).

warn_info_to_mode(_, _, _, _).
% warn_info_to_mode(V, PredPPKey, Gn1, Gn2) :-
%       \+ \+ ( (
%               ground_name(Gn1, N1),
%               ground_name(Gn2, N2),
%               prettyvars(t(V, PredPPKey, N1, N2)),
%               message(warning, ['In ', ''(PredPPKey), ': Variable ', ''(V), ' ', N1,
%                                 ' at entry and ', N2, ' on success.'])
%           ) ).
%
% ground_name(g,  ground).
% ground_name(f,  free).
% ground_name(nf, non_free).

applicable_point_trust(PPKey, PPKey1, Lit, Vars, mode, _, Pred, Mode) :-
    domain(An),
    knows_of(ground, An),
    Pred =.. [_|Mode],
    get_entry(ground, PPKey,  Lit, Vars, Pred, An, Mode, Entry),
    Entry = (_, GndInput),
    ( get_entry(ground, PPKey1, Lit, Vars, Pred, An, Mode, Entry1) ->
        Entry1 = (_, GndOutput)
    ; GndOutput = GndInput
    ),
    maplist(ground_info_to_mode(Pred:PPKey), GndInput, GndOutput),
    !.
% Success info of a builtin (e.g., =/2): its applicable trusted success info
% if there is any; otherwise, the types of its arguments at the success point
% of the literal (PPKey1). Builtins have no predicate-level info, and the types
% of their arguments may depend on each call.
applicable_point_trust(PPKey, PPKey1, Lit, Vars, TypeProp, success, Pred,
        Prop) :-
    type_of_goal(builtin(_), Lit),
    !,
    findall(Pred-Prop0,
        applicable_assr_prop(PPKey, Lit, Vars, TypeProp, success, Pred, Prop0),
        Props),
    ( Props = [] ->
        point_success_types(PPKey1, Lit, Vars, TypeProp, Pred, Prop)
    ;
        member(Pred-Prop, Props)
    ).
applicable_point_trust(PPKey, _, Lit, Vars, TypeProp, TypeAssr, Pred, Prop) :-
    applicable_assr_prop(PPKey, Lit, Vars, TypeProp, TypeAssr, Pred, Prop).

% Types of the arguments of the literal at its success point (PPKey1). Fails
% if there is no info at that point or the literal never succeeds.
point_success_types(PPKey1, Lit, Vars, TypeProp, Pred, Prop) :-
    knows_of(TypeProp, An),
    domain(An),
    Pred =.. [_|Args],
    get_entry(TypeProp, PPKey1, Lit, Vars, Pred, An, Args, Entry),
    Entry \== '$bottom',
    ( split_combined_domain(An,[],_,Domains) ->
        filter(knows_of(TypeProp), Domains, [Dom|_])
    ; Dom = An
    ),
    obtain_info(Dom, TypeProp, Args, Entry, Prop).

% Properties of the predicate (predicate-level info or assertions) that apply
% at the program point PPKey of the literal.
applicable_assr_prop(PPKey, Lit, Vars, TypeProp, TypeAssr, Pred, Prop) :-
    knows_of(TypeProp, An),
    domain(An),
    Pred =.. [_|Args],
    get_entry(TypeProp, PPKey, Lit, Vars, Pred, An, Args, Entry),
    get_prop_value(TypeProp, TypeAssr, Pred, Call, Prop),
    ( split_combined_domain(An,[],_,Domains) ->
        % TODO: kludge ---^, define domain operation to obtain list of (sub)domains
        filter(knows_of(TypeProp), Domains, [Dom|_])
    ; Dom = An
    ),
    (
        info_to_asub(Dom, perfect, Call, Args, CallASub, _, no), % TODO:[new-resources] unbound Sg!
        less_or_equal(Dom, Entry, CallASub) -> true
        ).
%% eq_asub(ground, (_, E1), (_, E2)) :-
%%      E1 == E2.
%% eq_asub(regtypes, ASub1, ASub2) :-
%%      maplist(eq_regtype, ASub1, ASub2).
%% eq_regtype(V1:(_Name1, Type1), V2:(_Name2, Type2)) :-
%%      V1 == V2,
%%      Type1 == Type2.
get_entry(TypeProp, PPKey, Lit, Vars, Pred, An, Args, Entry) :-
%       ShowWarning = warn(no),
    (
        get_absint(PPKey, An, Vars, ASub) ->
        true
%%          \+ \+ ( (
%%                  get_info(TypeProp, point, PPKey, Vars, Types),
%%                  info_to_asub(An, perfect, Types, Vars, ASub0, _, no) -> % TODO:[new-resources] unbound Sg!
%%                  (
%%                      eq_asub(TypeProp, ASub0, ASub) -> true
%%                  ;
%%                      message(warning, ['In ', Pred:PPKey,
%%                              ': get_info/info_to_asub Result\n', ''(ASub0),
%%                              '\nIs different of get_absint Result\n',
%%                              ''(ASub)]),
%%                      '$setarg'(1, ShowWarning, yes, true)
%%                  )
%%              ;
%%                  true
%%              ) )
    ;
        get_info(TypeProp, point, PPKey, Vars, Types),
        info_to_asub(An, perfect, Types, Vars, ASub, _, no) % TODO:[new-resources] unbound Sg!
    ),
    !,
    varset(Lit, SgVars),
    project(An, Lit, SgVars, _, ASub, Proj),
    call_to_entry(An, _, Lit, Args, Pred, not_provided, [], Proj, Entry0, _),
    get_prop(An, TypeProp, Entry0, Entry).

get_prop(An, TypeProp, Entry0, Entry) :-
    split_combined_domain(An, [Entry0], Entries, Domains), !,
    to_keylist(Domains, Entries, EnDom),
    filter(knows_of_(TypeProp), EnDom, [_-[Entry]|_]).
get_prop(_, _, Entry, Entry).

knows_of_(Prop, Dom-_) :- knows_of(Prop, Dom).

%       (arg(1, ShowWarning, yes) -> message(warning, ['Entry: ', ''(Entry)]) ; true).

compinfo_to_rel(Comp, Rel) :-
    member('native_props:relations'(_, Rel), Comp),
    !.
compinfo_to_rel(_, _).

:- pred compinfo_to_det/3 :: bound * list * list.

compinfo_to_det(upper, Comp, Det) :-
    compinfo_to_det_upper(Comp, Det).
compinfo_to_det(lower, Comp, Det) :-
    compinfo_to_det_lower(Comp, Det).

compinfo_to_det_upper(Comp, [0]) :-
    member('basic_props:fails'(_), Comp),
    !.
compinfo_to_det_upper(Comp, [1]) :-
    member('native_props:is_det'(_), Comp),
    !.
compinfo_to_det_upper(Comp, [Sol]) :- % The exact number of solutions is known
    member('native_props:num_solutions'(_, _, Sol), Comp),
    int(Sol),
    !.
compinfo_to_det_upper(_Comp, _).
%  :-
%       member('native_props:non_det'(_), Comp),
%       !.

compinfo_to_det_lower(Comp, [0]) :-
    member('basic_props:fails'(_), Comp),
    !.
compinfo_to_det_lower(Comp, [1]) :-
    member('native_props:not_fails'(_), Comp),
    !.
compinfo_to_det_lower(Comp, [0]) :-
    member('native_props:is_det'(_), Comp),
    !.
compinfo_to_det_lower(Comp, [2]) :-
    member('native_props:non_det'(_), Comp),
    !.
compinfo_to_det_lower(Comp, [Sol]) :- % The exact number of solutions is known
    member('native_props:num_solutions'(_, Sol), Comp),
    !.
compinfo_to_det_lower(_Comp, _).
% :-
%       member('basic_props:fails'(_), Comp),
%       !.

%

:- pred compinfo_to_cover/2 :: list * atm.

compinfo_to_cover(Comp, fail) :-
    member('native_props:not_covered'(_), Comp),
    !.
compinfo_to_cover(Comp, fail) :-
    member('basic_props:fails'(_), Comp),
    !.
compinfo_to_cover(Comp, true) :-
    member('native_props:covered'(_), Comp),
    !.
compinfo_to_cover(Comp, true) :-
    member('native_props:not_fails'(_), Comp),
    !.
compinfo_to_cover(Comp, Cover) :- % The exact number of solutions is known
    member('native_props:num_solutions'(_, Sol), Comp),
    !,
    (
        Sol > 0 ->
        Cover = true
    ;
        Cover = fail
    ).
compinfo_to_cover(_Comp, _).

:- pred compinfo_to_nf/2 :: list * atm.

compinfo_to_nf(Comp, fail) :-
    member('basic_props:fails'(_), Comp),
    !.
compinfo_to_nf(Comp, true) :-
    member('native_props:not_fails'(_), Comp),
    !.
compinfo_to_nf(Comp, NF) :- % The exact number of solutions is known
    member('native_props:num_solutions'(_, Sol), Comp),
    !,
    (
        Sol > 0 ->
        NF = true
    ;
        NF = fail
    ).
compinfo_to_nf(Comp, true) :-
    member('native_props:covered'(_), Comp),
    !.
compinfo_to_nf(_Comp, _).

compinfo_to_test_type(Comp, TestType) :-
    member('native_props:test_type'(_, TestType), Comp),
    !.
compinfo_to_test_type(_Comp, _).

% ------------------------------------------------------------------------
%! # Size Information Inference
%
%  Size information is read from success assertions.
%

succinfo_to_size(Pred, Approx, Succ, Mode, Measure, Size) :-
    copy_term([Pred, Succ], [Pred0, Succ0]),
    Pred0 =.. [_|Size],
    functor(Pred, F, A),
    maplist(prop_to_size_native, Succ0, Succ0n),
    measured_size_props(Succ0n, Size, Measure, Succ0m),
%       create_size_vars(SizeVars),
%       create_subst_list(SizeVars, Measure),
    match_input_sizes(Mode, Measure, 1, Size),
    subst_sizes(Size, Measure, Subst),
    group_size_props(Approx, Succ0m, Succ1),
    catch(maplist(match_size(Approx, Subst), Succ1),
        error(size_expr, SizeExpr),
        message(error, ['In assertion for ', ~~(F/A), ', size expression ',
                        ~~(SizeExpr), ' can only depend on input data sizes.'])).
%       approx_to_bound(Approx, Bound),
%       translate_to_sizes(Size, Bound).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%! ## Size Properties in Native Form
%
% The size properties of an assertion are matched in their native
% (internal) form, size/2, size/3 or size/4, obtained with
% prop_to_native/2. Other properties are kept as they are.

prop_to_size_native(Prop, NProp) :-
    prop_to_native(Prop, NProp0),
    size_native(NProp0),
    !,
    NProp = NProp0.
prop_to_size_native(Prop, Prop).

size_native(size(_, _)).
size_native(size(_, _, _)).
size_native(size(_, _, _, _)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%! ## Sizes with an Explicit Measure
%
% A size can also be written as size(Approx, Measure, Arg, Size), the
% form in which the analysis prints it. It is taken as size(Approx, Arg,
% Size) when Measure is the measure of Arg in the analysis, and ignored
% otherwise (the sizes would not be comparable).

measured_size_props([], _, _, []).
measured_size_props([Prop|Props], Args, Measure, Props1) :-
    ( Prop = size(Approx, M, Arg, Size) ->
        ( arg_measure(Args, Measure, Arg, M0), M0 == M ->
            Props1 = [size(Approx, Arg, Size)|Props2]
        ; Props1 = Props2 )
    ; Props1 = [Prop|Props2] ),
    measured_size_props(Props, Args, Measure, Props2).

arg_measure([A|_], [M|_], Arg, M) :- A == Arg, !.
arg_measure([_|As], [_|Ms], Arg, M) :- arg_measure(As, Ms, Arg, M).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%! ## Size Properties Grouping
%
% Size information for input and output arguments need a different treatment,
% that's why size props are grouped by the term they refer to beforehand.

group_size_props(Approx, Succ0, Succ2) :-
    foldl(group_size_props_(Approx), Succ0, _, Succ1),
    dic_to_list(Succ1, Succ2).

group_size_props_(Approx, Prop, Succ0, Succ1) :- size_prop(Approx, Prop, Arg), !,
    dic_lookup(Succ0, Arg, L0, O),
    ( O == old ->
        L1 = [Prop|L0],
        dic_replace(Succ0, Arg, L1, Succ1)
    ;
        L0 = [Prop],
        Succ1 = Succ0 ).
group_size_props_(_Approx, _Prop, Succ0, Succ0).

size_prop(_Approx, size(Arg, _), Arg) :- !.
size_prop(Approx, size(Approx, Arg, _), Arg) :- !.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

subst_sizes([],       [],          []).
subst_sizes([S|Size], [M|Measure], Subst0) :-
    (nonvar(S) -> SM =.. [M, S], Subst0 = [SM=S|Subst] ; Subst0 = Subst),
    subst_sizes(Size, Measure, Subst).

match_input_sizes([],           [],                 _,  []).
match_input_sizes([Mode|Modes], [Measure|Measures], N1, [S|Size]) :-
    match_input_size(Mode, Measure, N1, S),
    N is N1 + 1,
    match_input_sizes(Modes, Measures, N, Size).

match_input_size(+, void, _, 0) :- !.
match_input_size(+, _,    N, $(0, N)) :- !.
match_input_size(_, _,    _, _).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%! ## Size Properties Handling
%
% Size properties are reduced to a single element for each term, outputting an
% error message if necessary.

:- pred match_size/3 + possible_exceptions([error(size_expr, _)]).

match_size(Approx, Subst, Arg-SizeExprs) :- var(Arg), !,
    glb_sizes(Approx, SizeExprs, SizeExpr),
    subst_term(Subst, SizeExpr, Arg).
match_size(_Approx, Subst, Arg-SizeExprs) :-
    maplist(test_input_size(Arg, Subst), SizeExprs).

%! ### Input Arguments
%
% The size of an input argument must be of the form:
% `[[int|length|size]($(0,N)) | S]`, being `S` a number and `$(0,N)` the position
% of the argument in the head, i.e., for `p(A,B)`, being `A` an input integer
% argument, its size could be `int(A)`. If one of the input sizes does not fit
% these restrictions, an error message is output.

test_input_size(Arg, _Subst, SizeExpr) :-
    get_size(SizeExpr, Size),
    ( valid_input_size(Arg, Size) ->
        true
    ;
        error_message("Input argument ~q cannot have a size ~q", [Arg, Size]) ).

valid_input_size(_Arg, Size) :- number(Size), !.
valid_input_size(Arg, Size) :- Size =.. [_, Arg].

%! ### Output Arguments
%
% To infer the size of output arguments, the GLB `(min|max)` of the sizes
% expressed in the assertions is calculated.
%
% In case an output size is expressed in terms of another output size, an
% exception is thrown.

glb_sizes(Approx, SizeExprs0, SizeExpr) :-
    maplist(get_size_, SizeExprs0, SizeExprs1),
    glb_expr(Approx, SizeExprs1, SizeExpr).

get_size_(SizeExpr0, SizeExpr1) :-
    get_size(SizeExpr0, SizeExpr1),
    ( gnd(SizeExpr1) ->
        true
    ;
        throw(error(size_expr, SizeExpr1)) ).

get_size(size(_, Size), Size).
get_size(size(_, _, Size), Size).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%! ## Size Relations of Builtins
%
% The size relations of some builtins cannot be given in their trusted
% assertions, e.g., those of type-polymorphic builtins such as =/2, which
% depend on the measures and modes of each call. They are given here, and
% only set the output sizes that the trusted info leaves unbound. Outputs
% left unbound get the default size (see bottom/6).
% TODO: support more builtins.

builtin_sizes(Pred, Approx, Mode, Measure, Size) :-
    ( builtin_size_rel(Pred, Approx, Mode, Measure, Size) -> true ; true ).

builtin_size_rel('term_basic:='(_, _), _, Mode, Measure, Size) :-
    same_size(Mode, Measure, Size).
builtin_size_rel('term_basic:copy_term'(_, _), _, Mode, Measure, Size) :-
    same_size(Mode, Measure, Size).

same_size([M1, M2], [Me1, Me2], [S1, S2]) :-
    Me1 == Me2,
    ( M1 == (+), M2 == (-), var(S2) -> S2 = S1
    ; M1 == (-), M2 == (+), var(S1) -> S1 = S2
    ).

% ------------------------------------------------------------------------

compinfo_to_cost(_Pred, _Approx, [], _Mode, _Measure, Resources, Costs) :- !,
    length(Resources,L),
    length(Costs,L).
compinfo_to_cost(Pred, Approx, Comp, Mode, Measure, Resources, Costs) :-
    copy_term([Pred, Comp], [Pred0, Comp0]),
    Pred0 =.. [_|Size],
    match_input_sizes(Mode, Measure, 1, Size),
    subst_sizes(Size, Measure, Subst),
    maplist(match_cost(Comp0, Pred0, Approx, Subst), Resources, Costs).

:- use_module(resources(algebraic_res/vectors_res),
              [max_element/2, min_element/2]).
:- use_module(resources(res_assrt_defs/infertime_lib)).
:- use_module(resources(init_res/symtable_res)).

match_cost(Comp, Pred, Approx, Subst, Resource, Cost) :-
    find_applicable_costs(Pred, Approx, Subst, Resource, Comp, Comps),
    ( Comps == [] ->
        true
    ;
        glb_expr(Approx,Comps,Cost) ).

find_applicable_costs(Pred, Approx, Subst, Resource, Comp, Comps) :-
    foldl(find_applicable_costs_(Pred,Approx,Subst,Resource),Comp,Comps,[]).

find_applicable_costs_(Pred,Approx,Subst,Resource,
                       'resources_props:cost'(Pred,_,Approx,_,Resource,_,IF,CF),
                       [Cost|Comps0],Comps0) :- !,
    compact_cf(CF, IF, CFN),
    subst_term(Subst, CFN, Cost).
find_applicable_costs_(_Pred,_Approx,_Resource,_Subst,_Comp,Comps0,Comps0).

glb_expr(ub,Comp,Cost) :-
    min_element(Comp, Cost).
glb_expr(lb,Comp,Cost) :-
    max_element(Comp, Cost).

subst_term(Dic, Term, Subst) :-
    member(Term=Subst, Dic),
    !.
subst_term(_, Term, Term) :-
    var(Term),
    !,
    fail.
subst_term(Dic, Terms, Substs) :-
    Terms =.. [F|TermArgs],
    maplist(subst_term(Dic), TermArgs, SubstArgs),
    Substs =.. [F|SubstArgs].

match_size_metric([],          _).
match_size_metric([Prop|Succ], Pred) :-
    (
        Prop = 'native_props:size_metric'(Pred, V, Metric0) ->
        get_metric(Metric0, Metric),
        !,
        V = Metric
    ;
        true
    ),
    match_size_metric(Succ, Pred).

second_order_predicate(findall/3).

second_order_predicate_pred_arg(findall(_, P, _), P).

second_order_predicate_pred_num(Body, LitNum, Num) :-
    number_of_literals(Body, 1, Num1),
    Num is Num1 + LitNum.

legal_pred_arg(Pred) :-
    functor(Pred, F, N),
    F / N \== ','/2, % single literal
    \+ second_order_predicate(F/N). % non-second-order predicate
