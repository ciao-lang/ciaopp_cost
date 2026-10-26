:- module(compound_res, [
    calculate_compound_costs/5,
    compound_resource/1
], [assertions, regtypes, resources(inferres_decl)]).

:- doc(author, "V@'{i}ctor P@'{e}rez").

:- use_module(library(hiordlib), [foldl/4, maplist/3, maplist/4]).
:- use_module(library(lists), [member/2, nth/3]).
:- use_module(library(messages), [error_message/2]).

:- use_module(resources(res_assrt_defs/infertime_lib),
              [compound_resource/2, get_platform/2, platform_constants/4]).
:- use_module(resources(top_res/utility_res),
              [close_list/1, partition_members/5, to_keylist/3]).

%! \title Compound Resources
%
% Provides predicates to calculate compound costs once every atomic
% cost has been calculated.
%
%! # Compound Resources Filtering
%
% States wheter a resource is a `compound_resource`.
%

:- pred compound_resource(Resource)
   :: resource_id(Resource)
   + ( possibly_fails, not_covered ).

compound_resource(Resource) :-
    compound_resource(Resource, _).

%! # Compound Resources Definition
%
% Predicates to obtain `compound_resources` definitions, i.e., a list
% of resources or a list of resources and a cost function.
%

compound_resource_definition(Resource, Atomic, Fun) :-
    compound_resource_definition_(Resource, Res),
    unwrap_compound_resource(Res, Atomic, Fun).

unwrap_compound_resource(Resources#Fun, Resources, Fun) :- !.
unwrap_compound_resource(Resources, Resources, _Fun).

compound_resource_definition_(Resource, Definition) :-
    compound_resource(Resource, Res),
    component_resources(Res, Definition).

component_resources(Resources,Resources) :- list(Resources), !.
component_resources(Function,Resources#Funv) :-
    parse_function(Resources, Function, Funv),
    close_list(Resources).

%! ## Compound Cost Expression Parsing
%
% Predicates to parse arithmetic expressions defining
% `compound_resources`.
%

parse_function(_Resources,Expr,Expr) :- number(Expr), !.
parse_function(Resources,Resource,$(N)) :- atom(Resource), !,
    lookup_resource(N,Resources,Resource).
parse_function(Resources,Expr,Exprv) :-
    Expr =.. [Op|Operands],
    maplist(parse_function(Resources),Operands,Opv),
    Exprv =.. [Op|Opv].

lookup_resource(1,Resources,Resource) :- var(Resources), !,
    Resources = [Resource|_].
lookup_resource(1,[Resource|_],Resource) :- !.
lookup_resource(N,[_|Res],Resource) :-
    lookup_resource(M,Res,Resource),
    N is M + 1.

%! # Compound Cost Calculation
%
% Code to calculate compound costs.
%

:- pred calculate_compound_costs(BT, Approx, Resources, Costs0, Costs1)
   : ( term(BT), approx(Approx), list(resource_id,Resources),
       list(cost_expression,Costs0), var(Costs1) )
   => ( term(BT), approx(Approx), list(resource_id,Resources),
        list(cost_expression,Costs0), list(cost_expression,Costs1) )
   + ( not_fails, is_det ).

calculate_compound_costs(BT, Approx, Resources, Costs0, Costs1) :-
    maplist(compound_to_var, Resources, Costs0, Costs1),
    maplist(calculate_compound_cost(Approx, BT, Resources, Costs1),
            Resources, Costs1).

calculate_compound_cost(Approx, BTE, Resources, Costs, Resource, Cost) :-
    compound_resource_definition(Resource, Atomic, Fun),
    ( atomic_costs(Resources, Resource, Costs, Atomic, AtomicCosts) ->
        final_comp_cost(BTE, Approx, Atomic, AtomicCosts, Resource, Fun, Cost)
    ;
        Cost = bot ).
calculate_compound_cost(_Approx, _BTE, _Resources, _Costs, _Resource, _Cost).

final_comp_cost(BTE, Approx, Resources, Costs, Resource, Fun, Cost) :-
    component_costs(Approx, BTE, Resource, Resources, Costs),
    compound_cost(BTE, Approx, Resources, Costs, Resource, Cost, Fun).

% Does not allow recursively defining a comp_resource.
compound_cost(BT, Approx, _Resources, Costs, Resource, Cost, Fun) :-
    combine_resources(Fun, Resource, Costs, BT, Approx, Cost).

combine_resources(Fun, Resource, Costs, BT, Approx, Cost) :- var(Fun), !,
    get_platform(BT, Platform),
    get_platform_constants(Platform, Resource, Costs, Approx, Cost).
combine_resources(Fun, _Resource, Costs, _BT, _Approx, Cost) :-
    simplify_compound_expression(Fun,Costs,Cost).

%! ## Compound Costs as Resources Vector
%
% Original `compound_resources` are calculated as:
%
% sum(PC * C) if PC are provided
% sum(C)     else
%
% with PC = Platform Constants and C = costs.
%

:- use_module(resources(algebraic_res/vectors_res),
              [dot_product/3, summation/2]).

get_platform_constants(Platform, Resource, Costs, Approx, Cost) :-
    platform_constants(Platform, Resource, Approx, Constants), !,
    dot_product(Constants, Costs, Cost).
get_platform_constants(_Platform, _Resource, Costs, _Approx, Cost) :-
    summation(Costs, Cost).

%! ## Compound Cost from Arithmetic Expression
%
% `compound_resources` can also be represented as arithmetic
% expressions.
%
%! ### Compound Arithmetic Expressions Simplification
%
% Simplifies compound cost expressions.
%

:- use_module(resources(size_res/normalize__res), [substitute/4]).
:- use_module(resources(algebraic_res/simpl_form_res), [simplification/2]).

simplify_compound_expression(Expr0,Costs,Cost) :-
    foldl(insert_atomic_costs,Costs,1-Expr0,_-Expr1),
    simplification(Expr1,Cost).

insert_atomic_costs(Cost,N0-Expr0,N1-Expr1) :-
    substitute(Expr0,$(N0),Cost,Expr1),
    N1 is ++N0.

%! ## Finding Atomic Costs
%
% Predicate to find atomic costs in a cost vector.
%

atomic_costs(Resources, Resource, Costs, Atomic, AtomicCosts) :-
    partition_members(Resources, Costs, Atomic, AtomicCosts, NotFound),
    ( NotFound \== [] ->
        error_message(
            "compound_resource ~q is not defined in terms of available resources.~nUnable to find resources: ~w",
            [Resource, NotFound]),
        fail
    ;
        true ).

%! ## Obtaining Component Costs
%
% In order to calculate a compound cost, its atomic costs must have
% been calculated.
%

component_costs(_Approx, _BTE, _Resource, _Resources, Costs) :- ground(Costs), !.
component_costs(Approx, BTE, Resource, Resources, Costs) :-
    detect_recursiveness(Resources, Resource),
    maplist(calculate_compound_cost(Approx, BTE, Resources, Costs),
            Resources, Costs).

%! ### Recursiveness Detection
%
% Detect whether the compound resource has been recursively defined
% and fail if so.
%

% Detects recursiveness, but other pred enters infinite loop.
detect_recursiveness([], _Resource).
detect_recursiveness([Res|_Resources], Res) :- !, fail.
detect_recursiveness([Res|Resources], Resource) :-
    detect_indirect_recursiveness(Res, Resource),
    detect_recursiveness(Resources, Resource).

detect_indirect_recursiveness(Res, Resource) :-
    compound_resource_definition(Res, Atomic, _Fun),
    detect_recursiveness(Atomic, Resource).
detect_indirect_recursiveness(_Res, _Resource).

%! ## Fresh Cost Vector
%
% Creating a fresh cost vector such that compound costs are replaced
% by variables.
%

compound_to_var(Resource, _Comp, _) :- compound_resource(Resource), !.
compound_to_var(_Resource, Cost, Cost).
