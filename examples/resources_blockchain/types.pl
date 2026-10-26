:- module(_,[],[assertions, fsyntax, hiord, regtypes]).

%! \title tz Michelson types
%
%  See https://tezos.gitlab.io/whitedoc/michelson.html for a
%  description of Michelson types.
%

:- use_module(library(hiordlib), [foldl/4]).

% ------------------------------------------------------------------------------
%! # Types

:- export(address/1).
:- export(bool/1).
:- export(bytes/1).
:- export(chain_idt/1).
:- export(compare_return/1).
:- export(contract/1).
:- export(exec_input/1).
:- export(failed/1).
:- export(is_failed/1).
:- export(key/1).
:- export(key/3).
:- export(key_hash/1).
:- export(lambda/1).
:- export(left_ty/1).
:- export(left_ty/2).
:- export(map/1).
:- export(map/3).
:- export(michelson_false/1).
:- export(michelson_true/1).
:- export(mutez/1).
:- export(nat/1).
:- export(none/1).
:- export(operation/1).
:- export(transaction/1).
:- export(delegation/1).
:- export(option/1).
:- export(option/2).
:- export(pair/1).
:- export(pair/3).
:- export(right_ty/1).
:- export(right_ty/2).
:- export(set/1).
:- export(set/2).
:- export(signature/1).
:- export(some/1).
:- export(some/2).
:- export(timestamp/1).
:- export(union/1).
:- export(union/3).
:- export(unit/1).

:- regtype address/1.
address := ~string | address(~contract).

:- regtype bool/1.
bool := ~michelson_true | ~michelson_false.

:- regtype michelson_true/1.
michelson_true := true.

:- regtype michelson_false/1.
michelson_false := false.

:- regtype lambda/1.
lambda(lambda(~michelson_type,~michelson_type,~list(gnd))).

:- regtype bytes/1.
bytes := ~string.

:- regtype chain_idt/1.
chain_idt := ~gnd.

:- regtype contract/1.
contract := contract.

:- regtype compare_return/1.
compare_return := -1 | 0 | 1.

:- regtype is_failed/1.
is_failed := [~failed|_].

:- regtype failed/1.
failed := failed(_).

:- regtype mutez/1.
mutez := ~nnegint.  % (X) :- int(X), X =< 9223372036854775807.

:- regtype nat/1.
nat := ~nnegint.

:- regtype operation/1.
operation := ~transaction | ~delegation.

:- regtype transaction/1.
transaction := transaction(~gnd,~int,~contract).

:- regtype delegation/1.
delegation := delegation(~gnd,~int,~contract).

:- regtype timestamp/1.
timestamp := ~nnegint.

:- regtype pair/1.
pair := (_,_).

:- meta_predicate pair(pred(1), pred(1), ?).
:- regtype pair/3.
pair(Ta,Tb) := (~Ta,~Tb).

:- regtype unit/1.
unit := '()'.

:- meta_predicate union(pred(1), pred(1), ?).
:- regtype union/3.
union(Tl,Tr) := ~left_ty(Tl) | ~right_ty(Tr).

:- regtype union/1.
union := ~left_ty | ~right_ty.

:- meta_predicate left_ty(pred(1), ?).
:- regtype left_ty/2.
left_ty(T) := l(~T).

:- meta_predicate right_ty(pred(1), ?).
:- regtype right_ty/2.
right_ty(T) := r(~T).

:- regtype left_ty/1.
left_ty := l(_).

:- regtype right_ty/1.
right_ty := r(_).

:- regtype key_hash/1.
key_hash := ~int.

:- regtype map/1.
map := ~list(key).

:- regtype key/1.
key := ~pair.

:- meta_predicate map(pred(1), pred(1), ?).
:- regtype map/3.
map(Tk,Tv) := ~list(key(Tk,Tv)).

:- meta_predicate key(pred(1), pred(1), ?).
:- regtype key/3.
key(Ta,Tb) := ~pair(Ta,Tb).

:- regtype option/1.
option := ~none | ~some.

:- regtype some/1.
some := some(_).

:- regtype none/1.
none := none.

:- meta_predicate option(pred(1), ?).
:- regtype option/2.
option(T) := ~none | ~some(T).

:- meta_predicate some(pred(1), ?).
:- regtype some/2.
some(T) := some(~T).

:- meta_predicate set(pred(1), ?).
:- regtype set/2.
set(Ty) := ~list(Ty).

:- regtype set/1.
set := ~list.

:- regtype exec_input/1.
exec_input('$apply'(~michelson_type,~gnd,~lambda)).
exec_input := ~int.

:- regtype signature/1.
signature := ~string.

%! ## Metatypes

:- export(michelson_type/1).

:- regtype michelson_type/1.
michelson_type := ~address_type.
michelson_type := ~bool_type.
michelson_type := ~bytes_type.
michelson_type := ~key_hash_type.
michelson_type := ~int_type.
michelson_type := ~nat_type.
michelson_type := ~mutez_type.
michelson_type := ~string_type.
michelson_type := ~timestamp_type.
michelson_type(lambda(~michelson_type,~michelson_type)).
michelson_type(pair(~michelson_type,~michelson_type)).

:- export(address_type/1).
:- export(bool_type/1).
:- export(bytes_type/1).
:- export(key_hash_type/1).
:- export(int_type/1).
:- export(nat_type/1).
:- export(arithmetic_type/1).
:- export(mutez_type/1).
:- export(string_type/1).
:- export(timestamp_type/1).
:- export(lambda_type/3).
:- export(pair_type/3).

:- regtype address_type/1.
address_type := address.

:- regtype bool_type/1.
bool_type := bool.

:- regtype bytes_type/1.
bytes_type := bytes.

:- regtype key_hash_type/1.
key_hash_type := key_hash.

:- regtype int_type/1.
int_type := int.

:- regtype nat_type/1.
nat_type := nat.

:- regtype arithmetic_type/1.
arithmetic_type := ~nat_type | ~int_type.

:- regtype lambda_type/3.
lambda_type(Ta,Tb) := lambda(Ta,Tb) :- michelson_type(Ta), michelson_type(Tb).

:- regtype mutez_type/1.
mutez_type := mutez.

:- regtype string_type/1.
string_type := string.

:- regtype timestamp_type/1.
timestamp_type := timestamp.

:- regtype pair_type/3.
pair_type(Tl,Tr) := pair(Tl,Tr) :- michelson_type(Tl), michelson_type(Tr).

% ------------------------------------------------------------------------------
%! # Type Properties

:- export(constant_size_type/2).

constant_size_type(bool,1).
constant_size_type(mutez,8).
constant_size_type(pair(Ta,Tb)) := Size :-
    A = ~constant_size_type(Ta),
    B = ~constant_size_type(Tb),
    Size is A + B.

% ------------------------------------------------------------------------------
%! # Type Operations

:- export(unwrap_type/2).

unwrap_type(my_type(T)) := T.
unwrap_type(comparable_type(T)) := T.
unwrap_type(annotated(T,An)) := annotated(~unwrap_type(T),An).

:- export(develop_type/2).

develop_type(T) := Ty :-
    foldl(develop_type_,[T],Ty,[]).

develop_type_(pair(A,B),Ty1,Ty0) :- !,
    foldl(develop_type_,[A,B],Ty1,Ty0).
develop_type_(T,[~reduce_type(T)|Ty0],Ty0).

reduce_type(union(_,_)) := union.
reduce_type(map(_,_)) := map.
reduce_type(lambda(_,_)) := lambda.
reduce_type(option(_)) := option.
reduce_type(list(T)) := list(~reduce_type(T)).
reduce_type(annotated(T,_)) := ~reduce_type(T).
reduce_type(T) := T.
