:- module(res_common_gen, [
            current_common_resource_assr/3,
            current_common_resource_decl/2,
            display_autogen_message/0,
            write_res_common_rt/1,
            write_res_common_decl/1,
            write_res_common_assr/1],
        [assertions, hiord]).

:- use_module(library(hiordlib), [maplist/2]).
:- use_module(library(lists), [member/2]).
:- use_module(library(format)).
:- use_module(library(write), [portray_clause/1]).
:- reexport(library(stream_utils), [output_to_file/2]).
:- use_module(library(system), [mktemp_in_tmp/2, copy_file/3]).
:- use_module(library(system_extra), [move_if_diff/3]).

% Generated files are only replaced when their contents change, so that
% they keep their modification time and what is compiled from them is
% not compiled again (e.g., on each build of ciaopp_cost).

:- export(update_output_to_file/2).
:- meta_predicate update_output_to_file(goal, ?).
% Like output_to_file/2, but File is only replaced if it changes
update_output_to_file(Goal, File) :-
    mktemp_in_tmp('res-gen-XXXXXX', Tmp),
    output_to_file(Goal, Tmp),
    move_if_diff(Tmp, File, _).

:- export(update_copy_file/2).
% Copy From to To, only if To does not exist or is different
update_copy_file(From, To) :-
    mktemp_in_tmp('res-gen-XXXXXX', Tmp),
    copy_file(From, Tmp, [overwrite]), % (Tmp exists)
    move_if_diff(Tmp, To, _).

display_autogen_message :-
    format("%% WARNING: This file was auto generated.\n\n", []).

:- meta_predicate write_res_common_rt(pred(1)).

write_res_common_rt(CommonResourcePredicates) :-
    display_autogen_message,
    (
        CommonResourcePredicates(Predicates),
        maplist(portray_clause, Predicates),
        fail
    ;
        true
    ).

:- meta_predicate write_res_common_decl(pred(1)).

write_res_common_decl(CommonResourceDeclarations) :-
    display_autogen_message,
    (
        CommonResourceDeclarations(Assertions),
        maplist(portray_clause, Assertions),
        fail
    ;
        true
    ).

:- meta_predicate write_res_common_assr(pred(1)).

write_res_common_assr(CommonResourceAssertions) :-
    display_autogen_message,
    (
        CommonResourceAssertions(Assertions),
        maplist(portray_clause, Assertions),
        fail
    ;
        true
    ).

:- meta_predicate current_common_resource_assr(?, pred(3), ?).

current_common_resource_assr(ResourceAssrt, CurrentCommonResource,
        Assertion) :-
    CurrentCommonResource(_, Resource, ResourceFunc),
    member(Approx, [ub, lb]),
    Prop =.. [ResourceAssrt, Approx, Resource, ResourceFunc],
    Assertion = [(:- Prop)].

:- meta_predicate current_common_resource_decl(?, pred(2)).
current_common_resource_decl(Assertion, CurrentCommonResource) :-
    CurrentCommonResource(_, Resource),
    Assertion = [(:- resource(Resource))].
