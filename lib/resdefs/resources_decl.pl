:- package(resources_decl).

% TODO: Missing definitions.

:- use_package(assertions).
:- use_package(nativeprops).
:- use_package(basicmodes).
:- use_package(argnames).

:- multifile '$def$ru'/1.
:- multifile '$def$gru'/1.

% TODO: MH: This needs better explanation...
:- pred resource_usage(+Res,-Value) => num(Value) + no_rtcheck
 # "Unifies @var{Value} with the current usage for the resource @var{Res}.".

:- multifile resource_usage/2.

% TODO: MH: This needs better explanation...
:- pred global_resource_usage(+Res, -Value) => num(Value) + no_rtcheck
 # "Unifies @var{Value} with the current global usage for the resource
   @var{Res}.".

:- multifile global_resource_usage/2.

% ---------------------------------------------
%  Directives to define resources
% ---------------------------------------------

:- new_declaration(resource/1).
:- op(1170, fx, (resource)).

:- new_declaration(head_cost/3).
:- op(1170, fx, (head_cost)).

:- new_declaration(literal_cost/3).
:- op(1170, fx, (literal_cost)).

:- new_declaration(trust_default/1).
:- op(1170, fx, (trust_default)).

:- new_declaration(default_cost/3).
:- op(1170, fx, (default_cost)).

:- new_declaration(compound_resource/2).
% TODO: MH: Is compound_resource/1 used?
:- new_declaration(compound_resource/1).
:- op(1170, fx, (compound_resource)).

%  Directive to load cost predicates into CiaoPP
:- new_declaration(load_resource_module/1).

% ----------------------------------------------------------------------------
% Static profiling
% ----------------------------------------------------------------------------

%  Directive to define a cost center for static profiling
:- new_declaration(static_cost_center/1).
:- op(1170, fx, (static_cost_center)).

% ----------------------------------------------------------------------------
%  Granularity (controlling size of parallel tasks)
% ----------------------------------------------------------------------------
%  Directive to define the set of resources on which the granularity
%  analysis is applied. Used in resources_lib.
:- new_declaration(granularity_resources/1).
:- op(1170, fx, (granularity_resources)).

% ----------------------------------------------------------------------------
%  Java-related directives
% ----------------------------------------------------------------------------
% TODO: MH: Should be moved to a separate package for modules that are translated from java?
% (or are these really obsolete after the unification?)
:- new_declaration(java_mode/2).
:- op(1170, fx, (java_mode)).
:- new_declaration(java_measure/2).
:- op(1170, fx, (java_measure)).

% ----------------------------------------------------------------------------
%  Auxiliary
% ----------------------------------------------------------------------------

% TODO: MH: Does belong here?
:- argnames litinfo(literal, approx, extra).

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% TODO: This add_mod_to_directives/3 is an ugly kludge
:- load_compilation_module(library(resdefs/resources_tr)).
:- add_sentence_trans(resources_tr:add_mod_to_directives/3, 820).

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- new_declaration(platform/1).
:- op(1170, fx, (platform)).

:- new_declaration(platform_constants/3).
:- new_declaration(platform_constants/4).
