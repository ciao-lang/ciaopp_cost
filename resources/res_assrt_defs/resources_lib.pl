:- module(resources_lib,
        [get_all_resources/1,
         get_all_static_cost_centers/1,
         current_resources_by_approx/2,
         get_resources_by_approx/2,
         get_comp_assrt/3,
         get_head_cost_assrt/5,
         get_cost_assrt/5,
         get_literal_cost_assrt/5,
         is_defined_resource/3,
         load_resources_modules/0,
         cleanup_resources_db/0,
         get_measures_assrt/2,
         get_modes_assrt/2,
         remove_module_name/2, % TODO: duplicated! (see comment)
         trust_default/3,
         head_cost/3,
         literal_cost/3,
         default_cost/3,                    
         eval_cost_lit/3,
         get_gran_resources/1,
         get_program_info/8,
         set_program_info/8,
         get_dependency_info/6,
         set_dependency_info/6
        ],
        [assertions,regtypes,basicmodes,datafacts,
         resources(inferres_decl),
         library(resdefs/resources_decl),
         hiord,
         ciaopp(ciaopp_options)]).

:- doc(title,  "Resource assertions processing library").
:- doc(author, "Jorge Navas").
:- doc(author, "Edison Mera").
:- doc(author, "V@'{i}ctor P@'{e}rez").
:- doc(author, "Maximiliano Klemen").
:- doc(author, "Pedro L@'{o}pez (fixes in 2026)").

:- doc(module, "This module defines some predicates which are useful
        for writing programs which process resource assertions.").

:- doc(bug, "1. get_comp_assrt/3 should be called just
               once. Currently, it is called for each assertion (very
               inefficient).").

:- doc(bug, "When * assertions be eliminated, this part can be
              simplified, because it is not necessary to add the module
              qualifier to the cost function.").

:- use_package(library(compiler/p_unit/p_unit_argnames)).

%% :- use_module(engine(hiord_rt), [call/1]). % TODO: review uses here

:- use_module(engine(runtime_control), [module_split/3]).

:- use_module(library(hiordlib), [maplist/2, maplist/3]).
:- use_module(library(messages), [error_message/2, warning_message/2]).
:- use_module(library(terms)).
:- use_module(library(sort)).
:- use_module(library(aggregates), [findall/3]).
:- use_module(library(lists), [append/3, length/2, list_concat/2]).
:- use_module(library(compiler/p_unit/p_unit_db), [curr_file/2, source_clause/3]).
:- use_module(engine(stream_basic), [absolute_file_name/7]).
:- use_module(library(compiler),             [use_module/1]).
:- use_module(ciaopp(preprocess_flags),      [current_pp_flag/2]).
:- use_module(library(resdefs/rescostfunc), [compact_cf/3]).
:- use_module(resources(resources_basic)).
:- if(defined(has_ciaopp_java)).
:- use_module(ilciao(resources_java), [get_java_resources/1]).
:- else.
get_java_resources(_) :- fail. % (no Java frontend)
:- endif.
:- use_module(resources(res_assrt_defs/resources_lib_basic)).
:- use_module(resources(init_res/trusted_res)).
:- use_module(library(compiler/p_unit), [get_assertion/2,predicate_names/1]).
:- use_module(resources(time_res/compound_res), [compound_resource/1]).

:- pred get_all_resources_modules(ResourceModules) :: list(gnd) # "This
    predicate returns all modules containing the modules that define
    the cost functions dynamically.  We apply sort to avoid duplicates".

get_all_resources_modules(ResourceModules) :-
    findall(R, source_clause(_Key, directive(load_resource_module(R)),
            _Dict), ResourceModules0),
    sort(ResourceModules0, ResourceModules).

trust_default(Approx, Resource, Cost) :-
    source_clause(_Key, directive(trust_default(+(Defaults0))), _Dict),
    get_default(Defaults0, cost(Approx, Resource, Cost)).

:- pred load_resources_modules # "Loads dynamically all the resource
    modules specified in the module being analyzed, using the directive
    load_resource_module".

load_resources_modules :-
    get_all_resources_modules(ResourceModules),
    maplist(process_resource_module, ResourceModules).

process_resource_module(ResourceModule) :-
    curr_file(CurrFile, _),
    absolute_file_name(CurrFile, '_opt', '.pl', '.', _, _, BaseDir),
    absolute_file_name(ResourceModule, '_opt', '.pl', BaseDir, FileName,
        FileBase, Dir),
    use_module(FileName),
    atom_concat([Dir, '/', Module], FileBase),
    (init_resource(Module) -> true ; true).

:- pred get_all_resources(R) :: list(resource_id) # "This predicate returns all
resources in @var{R} defined in a module previously loaded.".

get_all_resources(Ress) :-
%       current_pp_flag(prog_lang, ciao), !,    -ULQ
    findall(R, resource(R), Ress0),
    sort(Ress0, Ress).

% We don't need to check the prog_lang, it will always be ciao since
% the analysis is transparent and all source languages are trasnformed
% into Ciao IR including resource definitions.

% get_all_resources(Ress) :-
%       current_pp_flag(prog_lang, java), !,
%       get_java_resources(Ress).

%For static profiling

all_possible_cost_centers(CCs):-
    predicate_names(PredNames),
    maplist(as_cost_center_,PredNames,CostCenterNames),
    get_all_resources(Res),
    create_cost_centers_(CostCenterNames,Res,CCs0),
    sort(CCs0,CCs).

get_all_static_cost_centers(CCs):-
    source_clause(_Key, directive(static_cost_center(all)),_Dict),!,
    predicate_names(PredNames),
    maplist(as_cost_center_,PredNames,CostCenterNames),
    get_all_resources(Res),
    create_cost_centers_(CostCenterNames,Res,CCs).    
get_all_static_cost_centers(CCs):-
    findall(CC0,(source_clause(_Key, directive(static_cost_center(CC0)), _Dict),declared_resource(CC0)),CCs0),
    (CCs0 = [] ->
        all_possible_cost_centers(CCs)
    ;
        sort(CCs0,CCs)
    ).

as_cost_center_(P/AN,PA):-
    atom_number(A,AN),
    atom_concat([P,'/',A],PA).

create_cost_centers_([],_,[]).
create_cost_centers_([CC|CCs],Res,ResCCs):-
    maplist(apply_(CC),Res,ResCCs0),
    create_cost_centers_(CCs,Res,ResCCs1),
    append(ResCCs0,ResCCs1,ResCCs).

apply_(Elem,Fun,FE):-
    FE =.. [Fun,Elem].



% TODO: Throw an exception if the resource is not declared previously.
declared_resource(ResCC):-
    ResCC =.. [Res,_CC],
    resource(Res),!.

% For granularity analysis
get_gran_resources(Rs) :-
    source_clause(_Key, directive(granularity_resources(Rs_u)), _Dic),
    maplist(resource, Rs_u),
    sort(Rs_u, Rs).
get_gran_resources([none]).

:- pred current_resources_by_approx(Approximation, Resources)
   : var * var
   => approx * list(resource_id)
   # "Gives using backtracking the list of all @var{Resources} for
    each @var{Approximation}, but only if @var{Resources} is not
    empty.".
% fixed using rtcheck -- EMM
current_resources_by_approx(Approx, Resources) :-
    current_pp_flag(prog_lang, ciao), !,
    approx(Approx),
    get_resources_by_approx(Approx, Resources),
    Resources \== [].
current_resources_by_approx(_, AllResources) :-
    current_pp_flag(prog_lang, java), !,
    get_java_resources(AllResources).

:- pred get_resources_by_approx(Approximation, Resources)
   : approx * var
   => approx * list(resource_id)
   # "@var{Resources} is a list of resources for the specified
    @var{Approximation}.".

get_resources_by_approx(Approx, Resources) :-
    findall(Res, resource_by_approx_prop(Res, Approx), Resources0),
    sort(Resources0, Resources).

resource_by_approx_prop(Res, Approx) :-
    resource(Res),
    current_resource_by_approx_prop(Res, Approx).

%% MH: The code commented out below was an attempt to add default
%% defintions on the fly, but it may interfere with nondeterministic
%% calls from the resource analyzers. Commented out for now and done
%% as an expansion.

head_cost(Approx, Res, Func) :-
    source_clause(_Key, directive(head_cost(Approx, Res, Func)), _Dict).
%%      !.
%% head_cost(Approx, Res, Default) :-
%%      Default = 0, % Putting 0 for both upper and lower
%%      add_default_cost_directive(head_cost, Approx, Res, Default).

literal_cost(Approx, Res, Func) :-
    source_clause(_Key, directive(literal_cost(Approx, Res, Func)), _Dict).
%%      !.
%% literal_cost(Approx, Res, Default) :-
%%      Default = 0, % Putting 0 for both upper and lower
%%      add_default_cost_directive(literal_cost, Approx, Res, Default).

default_cost(Approx, Res, Func) :-
    source_clause(_Key, directive(default_cost(Approx, Res, Func)), _Dict).
%%      !.
%% default_cost(ub, Res, Default) :-
%%      Default = inf,
%%      add_default_cost_directive(default_cost, ub, Res, Default).
%% default_cost(lb, Res, Default) :-
%%      Default = 0,
%%      add_default_cost_directive(default_cost, lb, Res, Default).

%% add_default_cost_directive(DirType, Approx, Res, Default) :-
%%      Dir =.. [DirType, Approx, Res, Default],
%%      note_message(
%%            "No ~q ~q defined for resource ~q: taking ~q as default.",
%%            [DirType,Approx,Res,Default]),
%%      note_message("Adding directive "":- ~q"".", [Dir]),
%%      source_clause(ResKey, directive(resource(Res)), Dict),
%%      clause_locator(ResKey,Loc),
%%      clause_key(1,NewKey), % Head is 1 for user directives
%%      add_clause_locator(NewKey,Loc),
%%      % rewrite_source_clause(1,head_cost(Approx, Res, Default),NewKey,_Clause), % clause(1,head_cost(ub,foo,0):1/0/64/1)
%%         % For Dict we are simply reusing the one from the resource def since we know it is empty
%%      assertz_fact(source_clause(NewKey, directive(Dir), Dict)).


comp_assr(Approx, Res, 'resources_props:cost'(_, _, Approx, _, Res, _, _, _)).
comp_assr(Approx, Res, 'resources_props:head_cost'(_, Approx, Res, _)).
comp_assr(Approx, Res, 'resources_props:literal_cost'(_, Approx, Res, _)).

current_resource_by_approx_prop(Res, bot) :- compound_resource(Res), !.
current_resource_by_approx_prop(Res, Approx) :-
    ( head_cost(Approx, Res, _) -> true
    ; literal_cost(Approx, Res, _) -> true
    ;
        get_assertion(_Pred, as${status => trust, comp =>Comps}),
        comp_assr(Approx, Res, CompAssr),
        member(CompAssr, Comps)
    -> true
    % VP: local compound_resources calculation:
    %% ;
        %% compound_resource(Res, CompRess),
        %% maplist(rev_current_resource_by_approx_prop(Approx), CompRess)
    ).

rev_current_resource_by_approx_prop(Approx, Res) :-
    current_resource_by_approx_prop(Res, Approx).

:- pred get_comp_assrt(?Pred, +Status, -Comps) # "This predicate
    returns in @var{Comps} a list of the @tt{''Comp''} assertions
    (conjunction of terms) whose status is defined by @var{Status}
    and associated with the predicate @var{Pred}. @var{Comps}
    contains all @tt{''Comp''} assertions including those from
    different clauses. If @var{Pred} is var then @var{Comps}
    contains all the @tt{''Comp''} assertions of the program. ".

% fixed using rtcheck -- EMM
get_comp_assrt(Pred, Status, Comps) :-
    var(Pred),
    !,
    findall(C, get_assertion(Pred, as${status =>Status, comp =>C}),
        Comps_list),
    list_concat(Comps_list, Comps),
    assert_assrts_from_directives.
% Pred is expanded with the module name or var !!
get_comp_assrt(Pred, Status, Comps) :-
    findall(C,
        ( get_assertion(Pred, as${status =>Status, comp =>C}) ;
            get_assertion(Asterisk, as${status =>Status, comp =>C}),
            atom(Asterisk),
            atom_concat(_, ':*', Asterisk) ),
        Comps_list),
    list_concat(Comps_list, Comps),
    assert_assrts_from_directives.
% Pred is not expanded with the module name or var because it's a builtin !!
%% Review this !!
% :- use_module(library(compiler/p_unit/native)).
% get_comp_assrt(Pred,Status,Comps):-
%       findall(C,
%               ( get_assertion(Pred,as${status=>Status,comp=>C})),
%               Comps_list),
%       list_concat(Comps_list,Comps).

% Pred is expanded !!
:- pred get_head_cost_assrt(+Comps, +Approx, +LitInfo, +Res, -Vals) #
"@var{Vals} is a list of general form expressions indexed by
    the resource @var{Res}, the literal information @var{LitInfo},
    and its approximation @var{Approx} from the
    @tt{head_cost} properties belonging to the list of
    @tt{''Comp''} assertions @var{Comps}. If @var{Pred} is '*'
    then the assertion will be applicable for each predicate
    belonging to the module. A property given for the predicate
    itself replaces those given for the whole module.".

get_head_cost_assrt(Comps, Approx, LitInfo, Res, Vs) :-
    get_resource_assrt_by_scope('resources_props:head_cost', Comps,
        Approx, LitInfo, Res, Vs).


% Pred is expanded !!
:- pred get_literal_cost_assrt(+Comps, +Approx, +LitInfo, +Res, -Vals) #
"@var{Vals} is a list of general form expressions indexed by
    the resource @var{Res}, the literal information @var{LitInfo},
    and its approximation @var{Approx} from the @tt{literal_cost}
    properties belonging to the list of @tt{''Comp''} assertions
    @var{Comps}.  If @var{Pred} is '*' then the assertion will be
    applicable for each predicate belonging to the module. A property
    given for the predicate itself replaces those given for the whole
    module.".

get_literal_cost_assrt(Comps, Approx, LitInfo, Res, Vs) :-
    get_resource_assrt_by_scope('resources_props:literal_cost', Comps,
        Approx, LitInfo, Res, Vs).

% The properties given for the predicate itself if there are any, else
% those given for the whole module (in Comps or as directives,
% including the defaults added by resdefs).
get_resource_assrt_by_scope(Type, Comps, Approx, LitInfo, Res, Vs) :-
    get_resource_assrt_own(Comps, Type, Approx, LitInfo, Res, Vs0),
    Vs0 = [_|_],
    !,
    Vs = Vs0.
get_resource_assrt_by_scope(Type, Comps, Approx, LitInfo, Res, Vs) :-
    Pred = '_:*',
    get_resource_assrt_from_directives(Type, Pred, Res_assrts),
    append(Comps, Res_assrts, Comps0),
    get_resource_assrt(Comps0, Type, Approx, LitInfo, Res, Vs).

get_resource_assrt_own([],     _,    _,      _,       _,   []).
get_resource_assrt_own([P|Ps], Type, Approx, LitInfo, Res, Vs) :-
    litinfo_get_lit(LitInfo, Pred),
    (
        P =.. [Type, Pred0, Approx, Res, Cost_Pred],
        Pred0 \== '_:*', Pred0 = Pred ->
        eval_cost_lit_approx(Approx, Cost_Pred, LitInfo, Value),
        Vs = [Value|Vs1]
    ;
        Vs = Vs1
    ),
    !,
    get_resource_assrt_own(Ps, Type, Approx, LitInfo, Res, Vs1).

get_resource_assrt([],     _,    _,      _,       _,   []).
get_resource_assrt([P|Ps], Type, Approx, LitInfo, Res, Vs) :-
    litinfo_get_lit(LitInfo, Pred),
    (
        P =.. [Type, Pred0, Approx, Res, Cost_Pred],
        (Pred0 = '_:*' ; Pred0 = Pred) ->
        eval_cost_lit_approx(Approx, Cost_Pred, LitInfo, Value),
%           translate_assrt_function_to_gen_form(Pred, _,
%               resource(Value),
%               resource(GenFormProp)),
        GenFormProp = Value,
        Vs = [GenFormProp|Vs1]
    ;
        Vs = Vs1
    ),
    !,
    get_resource_assrt(Ps, Type, Approx, LitInfo, Res, Vs1).

:- pred eval_cost_lit(+Cost_Pred, +Lit, -Value) # "@var{Cost_Pred} is the
    functor (not expanded with the module name) of a
    meta-predicate which has always two arguments: its
    corresponding clause and a general form expression which is
    the result of evaluating some operation over the clause
    defined by the meta-predicate associated with @var{Cost_Pred}.
    @var{Lit} is the literal (The Head or in the Body) over which
    apply @var{Cost_Pred}, and @var{Value} is the result of such
    evaluation.".

eval_cost_lit(CostPred, LitInfo, Value) :-
    eval_cost_lit_(CostPred, LitInfo, Value),
    !.
eval_cost_lit(Head, LitInfo, _) :-
    eval_cost_lit_error(Head, LitInfo).

:- pred eval_cost_lit_approx(+Approx, +Cost_Pred, +Lit, -Value)
# "Like @pred{eval_cost_lit/3}, but if @var{Cost_Pred} cannot be
   evaluated on @var{Lit} then (besides the error message)
   @var{Value} is the trivial cost for the approximation @var{Approx}
   (@tt{inf} for upper bounds, @tt{0} for lower bounds), instead of
   being left unbound.".

eval_cost_lit_approx(_Approx, CostPred, LitInfo, Value) :-
    eval_cost_lit_(CostPred, LitInfo, Value),
    !.
eval_cost_lit_approx(Approx, Head, LitInfo, Value) :-
    eval_cost_lit_error(Head, LitInfo),
    approx_bottom(Approx, Value).

eval_cost_lit_(Cost, _, Cost) :-
    num(Cost),
    !.
eval_cost_lit_(inf, _, inf) :-
    !.
eval_cost_lit_(CostPred, LitInfo, Value) :-
    module_split(CostPred, _, P),
%       curr_file(Mod, _),
%       use_module(Mod),
    Head3 =.. [P, LitInfo, Value],
    call(_:Head3), % TODO: Dangerous!!
    !.

eval_cost_lit_error(Head, LitInfo) :-
    error_message("The second argument of the property head_cost
    or literal_cost corresponding to ~q cannot be executed: ~w", [Head,
            LitInfo]).

% Pred is expanded !!
:- pred get_cost_assrt(+Comps, +Approx, +Pred, +Res, -Vals)
# "@var{Vals} is a list of general form expressions indexed by the resource
@var{Res}, the predicate @var{Pred}, and its approximation @var{Approx}
from the @tt{cost} properties belonging to the list of
@tt{''Comp''} assertions @var{Comps}.".

% :- test get_cost_assrt(['resources_props:cost'(*, ub, steps,
%       resource(0.5*exp(length(A),2)+1.5*length(A)+1) )], ub,
%       'nrev_assrt:nrev'(A,B), steps, Vals) => ( Vals ==
%       [resource(0.5*exp($(0,1),2)+1.5* $(0,1)+1)] ) # "Example
%       converting assrt to gen form.".


get_cost_assrt(Comps, Approx, LitInfo, Res, Vals) :-
    litinfo_get_lit(LitInfo, Lit),
    get_cost_assrt_(Comps, Approx, LitInfo, Lit, Res, Vals).

get_cost_assrt_([],     _,      _,       _,    _,   []).
get_cost_assrt_([P|Ps], Approx, LitInfo, Pred, Res, [GenFormProp|Vs]) :-
    P = 'resources_props:cost'(Pred, _, Approx, _, Res, _, IF, CFN),
    !,
    compact_cf(CFN, IF, CF),
    translate_assrt_function_to_gen_form(Pred, _,
        resource(CF), resource(GenFormProp)),
    get_cost_assrt_(Ps, Approx, LitInfo, Pred, Res, Vs).
get_cost_assrt_([_|Ps], Approx, LitInfo, Pred, Res, Vs) :-
    !,
    get_cost_assrt_(Ps, Approx, LitInfo, Pred, Res, Vs).

% Head is expanded with the module name
:- pred is_defined_resource(+Head, +Res, +Approx) # "Succeeds if a resource
@var{Res} and type @var{Approx} has been defined by the user for the
predicate @var{Head}.".

is_defined_resource(Head, Res, Approx) :-
    get_comp_assrt(Head, trust, Comps),
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%       functor(Head,F,A),
%       module_split(F,_,F0),
%       functor(Head0,F0,A),!,
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    is_defined_resource_assrt(Comps, Approx, Res, Head).

% Head is expanded !!
:- pred is_defined_resource_assrt(+Comps, +Approx, +Res, Head).
is_defined_resource_assrt([P|_], Approx, Res, Head) :-
    ( P = 'resources_props:head_cost'('_:*', Approx, Res, _)
    ; P = 'resources_props:cost'('_:*', _, Approx, _, Res, _, _, _)
    ; P = 'resources_props:literal_cost'('_:*', Approx, Res, _)
    ; P = 'resources_props:head_cost'(Head, Approx, Res, _)
    ; P = 'resources_props:cost'(Head, _, Approx, _, Res, _, _, _)
    ; P = 'resources_props:literal_cost'(Head, Approx, Res, _)
    ), !.
is_defined_resource_assrt([_|Ps], Approx, Res, Head) :-
    is_defined_resource_assrt(Ps, Approx, Res, Head).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% NOTE: perhaps you only need:

% translate_assrt_function_to_gen_form_(Goal,AssrtExp,GenFormExp):-
%         Goal=..[_|Args],
%         create_dict(Args,0,Dic),
%       rename_assrt_function(AssrtExp,Dic,GenFormExp).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Predicates for supporting assertions defined through directives
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% only for Java analysis
:- data java_mode/2.
:- data java_measure/2.

:- data directives_read/0.

% ------------------------------------------------------------------------

:- data program_info/8.

:- doc(get_program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error),
   "If available, returns program information previously stored
   via @pred{set_program_info/8}").

:- pred get_program_info(-BT, -ST, -SCCG, -GT, -GCG, -Directs, -DirDicts, -Error).

get_program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error) :-
    current_fact(program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error)).

:- doc(set_program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error),
   "Stores program information to be returned by
   @pred{get_program_info/8}").

:- pred set_program_info(+BT, +ST, +SCCG, +GT, +GCG, +Directs, +DirDicts, +Error)
   + det.

set_program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error) :-
    assertz_fact(program_info(BT, ST, SCCG, GT, GCG, Directs, DirDicts, Error)).

% ------------------------------------------------------------------------

:- data dependency_info/6.

:- doc(get_dependency_info(Key, ST, Adg, Ldg, Gvars, Error), "If
   available, returns dependency information previously stored via
   @pred{set_dependency_info/6} in key @var{Key}.").

:- pred get_dependency_info(+Key, ?ST, -Adg, -Ldg, -Gvars, -Error).

get_dependency_info(Key, ST, Adg, Ldg, Gvars, Error) :-
    current_fact(dependency_info(Key, ST, Adg, Ldg, Gvars, Error)).

:- doc(set_dependency_info(Key, +ST, Adg, Ldg, Gvars, Error), "Stores
   dependency information to be returned by
   @pred{get_dependency_info/4} in key @var{Key}.").

:- pred set_dependency_info(+Key, +ST, +Adg, +Ldg, +Gvars, +Error)
   + det.

set_dependency_info(Key, ST, Adg, Ldg, Gvars, Error) :-
    assertz_fact(dependency_info(Key, ST, Adg, Ldg, Gvars, Error)).

% ------------------------------------------------------------------------

cleanup_resources_db :-
    retractall_fact(java_mode(_, _)),
    retractall_fact(java_measure(_, _)),
    retractall_fact(directives_read),
    retractall_fact(program_info(_,_,_,_,_,_,_,_)),
    retractall_fact(dependency_info(_,_,_,_,_,_)).

assert_assrts_from_directives :-
    directives_read, !.
assert_assrts_from_directives :- !,
% head_cost and literal_cost
    ( % measures and modes (only for Java analysis)
        current_pp_flag(prog_lang, java) ->
        findall(java_measure(F/A, Measures),
            source_clause(_Key, directive(java_measure(F/A, Measures)),
                _Dict), Measure_assrts),
        findall(java_mode(F/A, Modes),
            source_clause(_Key, directive(java_mode(F/A, Modes)),
                _Dict),       Mode_assrts),
        asserta_all_if_java(Measure_assrts),
        asserta_all_if_java(Mode_assrts)
    ;
        true
    ),
    assertz_fact(directives_read).

current_resource_assrt('resources_props:head_cost', '_:*', Approx, Resource,
        Cost_Func) :-
    head_cost(Approx, Resource, Cost_Func).
current_resource_assrt('resources_props:literal_cost', '_:*', Approx, Resource,
        Cost_Func) :-
    literal_cost(Approx, Resource, Cost_Func).

% JNL (12/11/07)
% several measures for the same predicate is allowed.
% several modes for the same predicate NOT.
asserta_all_if_java([]).
asserta_all_if_java([X|Xs]) :-
    assert_if_more_specific(X),
    asserta_all_if_java(Xs).

assert_if_more_specific(java_measure(F/A, Measures_New)) :-
    java_measure(F/A, Measures_Old), !,
    apply_more_specific_measure(Measures_Old, Measures_New, F/A, Measures),
    retract_fact(java_measure(F/A, _)),
    assertz_fact(java_measure(F/A, Measures)).
assert_if_more_specific(java_measure(F/A, Measures)) :-
    assertz_fact(java_measure(F/A, Measures)).

assert_if_more_specific(java_mode(F/A, Modes)) :-
    java_mode(F/A, Modes), !,
    error_message("More than one mode assertions for ~q/~q", [F, A]),
    !, fail.
assert_if_more_specific(java_mode(F/A, Modes)) :-
    assertz_fact(java_mode(F/A, Modes)).

% apply_more_specific_measure(+Measures_Old,+Measures_New,+F/A,-Measures)
% Note this predicate is not the glb of the measures. 

apply_more_specific_measure([],         [],        _,   []).
apply_more_specific_measure([void|Ms0], [_M1|M1s], F/A, [void|Ms]) :-
% warning_message("Downgrading a measure ~q in ~q/~q",[M1,F,A]),
    apply_more_specific_measure(Ms0, M1s, F/A, Ms).
apply_more_specific_measure([_M0|Ms0], [void|M1s], F/A, [void|Ms]) :-
% warning_message("Downgrading a measure ~q in ~q/~q",[M0,F,A]),
    apply_more_specific_measure(Ms0, M1s, F/A, Ms).
apply_more_specific_measure([int|Ms0], [_M1|M1s], F/A, [int|Ms]) :-
    apply_more_specific_measure(Ms0, M1s, F/A, Ms).
apply_more_specific_measure([_|Ms0], [int|M1s], F/A, [int|Ms]) :-
    apply_more_specific_measure(Ms0, M1s, F/A, Ms).
apply_more_specific_measure([M0|Ms0], [M1|M1s], F/A, [M0|Ms]) :-
    M0 == M1, !,
    apply_more_specific_measure(Ms0, M1s, F/A, Ms).
apply_more_specific_measure([M0|Ms0], [M1|M1s], F/A, [M0|Ms]) :-
    error_message("The predicate ~q/~q has incompatible measures ~q \= ~q",
        [F, A, M0, M1]), !,
    apply_more_specific_measure(Ms0, M1s, F/A, Ms).


get_resource_assrt_from_directives(Type, Pred, Assrts) :-
    findall(Assrt,
        ( current_resource_assrt(Type, Pred, Approx, Resource,
                Cost_Func),
            Assrt =.. [Type, Pred, Approx, Resource, Cost_Func] ),
        Assrts).


:- pred get_measures_assrt(+Pred, -Measures).
% only for getting measures from Java programs
get_measures_assrt(F/A, Measures) :-
    remove_module_name(F, F0),
    assert_assrts_from_directives,
    java_measure(F0/A, Measures),
    check_java_measures(F/A, Measures).

:- pred get_modes_assrt(+Pred, -Modes).
% only for getting modes from Java programs
get_modes_assrt(F/A, Modes) :-
    remove_module_name(F, F0),
    assert_assrts_from_directives,
    java_mode(F0/A, Modes),
    check_java_modes(F/A, Modes).

check_java_measures(_/A, Measures) :-
    length(Measures, A),
    java_measure(Measures).
check_java_measures(F/A, _) :-
    warning_message("Invalid Java measure info for ~q", [F/A]).

check_java_modes(_/A, Modes) :-
    length(Modes, A),
    java_mode(Modes).
check_java_modes(F/A, _) :-
    warning_message("Invalid Java mode info for ~q", [F/A]).

% TODO: duplicated! (it is called unexpand/2 in other modules)
remove_module_name(ModPred, Pred) :-
    module_split(ModPred, _, Pred0), !, Pred = Pred0.
remove_module_name(Pred, Pred).

:- regtype java_measure/1.
java_measure([]).
java_measure([void|Ms]) :-
    java_measure(Ms).
java_measure([int|Ms]) :-
    java_measure(Ms).
java_measure([size|Ms]) :-
    java_measure(Ms).

:- regtype java_mode/1.
java_mode([]).
java_mode([+|Ms]) :-
    java_mode(Ms).
java_mode([-|Ms]) :-
    java_mode(Ms).
