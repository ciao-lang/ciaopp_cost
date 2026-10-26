:- package(_).

:- use_package(assertions).

:- use_module(ciaopp_examples(resources_blockchain/michelson_preds)).
:- use_module(ciaopp_examples(resources_blockchain/types)).

%! \title Michelson instructions semantics.
%
% Michelson instructions semantics common to all Tezos cost models.
%

%! # Predicates Assertions

%! ## Gas Consuming

%! ### Stack Ops

:- trust pred '$drop'(A)
   => term(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$dup'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$swap'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$const'(A)
   => gnd(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Options

:- trust pred cons_some(E,F)
   => ( gnd(E), some(F), gnd(F) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred cons_none(A)
   => none(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$if_none'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Pairs

:- trust pred '$cons_pair'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$car'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$cdr'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Unions

:- trust pred left(A,B)
   => ( term(A), left_ty(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred right(A,B)
   => ( term(A), right_ty(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$if_left'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Lists

:- trust pred cons(A,B,C)
   => ( gnd(A), list(B), list(C), gnd(C), size(C,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred cons(A,B,C)
   : list(Ty,B)
   => ( gnd(A), list(Ty,B), list(Ty,C), gnd(C), size(C,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred nil(L)
   => ( list(L), gnd(L), size(L,0) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$if_cons'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$list_iter'(L)
   => list(L)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$list_map'(L)
   => list(L)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$map'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$map_end'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred list_size(A, B)
   => ( list(A), int(B), size(B,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$iter'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$iter_end'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Sets

:- trust pred empty_set(A)
   => set(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$set_to_list'(A)
   => set(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$set_iter'(L)
   => set(L)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_size(A,B)
   => ( set(A), int(B), size(B,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! #### set_mem

:- trust pred set_mem_mutez(A,B,C)
   => ( mutez(A), set(mutez,B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_mem_bool(A,B,C)
   => ( bool(A), set(bool,B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_mem_int(A,B,C)
   => ( int(A), set(int,B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_mem_string(A,B,C)
   => ( string(A), set(string,B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_mem_bytes(A,B,C)
   => ( bytes(A), set(bytes,B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

% TODO: More types

%! #### set_update

:- trust pred set_update_mutez(A,B,C,D)
   => ( bool(A), set(mutez,B), mutez(C), set(mutez,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_update_bool(A,B,C,D)
   => ( bool(A), set(bool,B), bool(C), set(bool,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_update_int(A,B,C,D)
   => ( bool(A), set(int,B), int(C), set(int,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_update_string(A,B,C,D)
   => ( bool(A), set(string,B), string(C), set(string,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_update_bytes(A,B,C,D)
   => ( bool(A), set(bytes,B), bytes(C), set(bytes,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ##### set_insert

:- trust pred set_insert_mutez(B,C,D)
   => ( set(mutez,B), mutez(C), set(mutez,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_insert_bool(B,C,D)
   => ( set(bool,B), bool(C), set(bool,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_insert_int(B,C,D)
   => ( set(int,B), int(C), set(int,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_insert_string(B,C,D)
   => ( set(string,B), string(C), set(string,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_insert_bytes(B,C,D)
   => ( set(bytes,B), bytes(C), set(bytes,D),
        size(ub,D,length(B)+1), size(lb,D,length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ##### set_erase

:- trust pred set_erase_mutez(B,C,D)
   => ( set(mutez,B), mutez(C), set(mutez,D),
        size(ub,D,length(B)), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_erase_bool(B,C,D)
   => ( set(bool,B), bool(C), set(bool,D),
        size(ub,D,length(B)), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_erase_int(B,C,D)
   => ( set(int,B), int(C), set(int,D),
        size(ub,D,length(B)), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_erase_string(B,C,D)
   => ( set(string,B), string(C), set(string,D),
        size(ub,D,length(B)), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_erase_bytes(B,C,D)
   => ( set(bytes,B), bytes(C), set(bytes,D),
        size(ub,D,length(B)), size(lb,D,length(B)-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

% TODO: More types

%! ### Maps

:- trust pred empty_map(A)
   => ( map(A), size(A,0) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$map_to_list'(A)
   => map(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$map_map'(M)
   => map(M)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$map_iter'(M)
   => map(M)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_size(A,B)
   => ( map(A), int(B), size(B,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! #### map_mem

:- trust pred map_mem_int(A,B,C)
   => ( int(A), map(B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_mem_mutez(A,B,C)
   => ( mutez(A), map(B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_mem_bool(A,B,C)
   => ( bool(A), map(B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_mem_string(A,B,C)
   => ( string(A), map(B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_mem_bytes(A,B,C)
   => ( bytes(A), map(B), bool(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

% TODO: More types

%! #### map_get

:- trust pred map_get_int(A,B,C)
   => ( int(A), map(B), option(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_int(A,B,C)
   : map(int,Ty,B)
   => ( int(A), map(int,Ty,B), option(Ty,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_mutez(A,B,C)
   => ( mutez(A), map(B), option(mutez,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_mutez(A,B,C)
   : map(mutez,Ty,B)
   => ( mutez(A), map(mutez,Ty,B), option(Ty,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_bool(A,B,C)
   => ( bool(A), map(B), option(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_bool(A,B,C)
   : map(bool,Ty,B)
   => ( bool(A), map(bool,Ty,B), option(Ty,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_string(A,B,C)
   => ( string(A), map(B), option(string,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_string(A,B,C)
   : map(string,Ty,B)
   => ( string(A), map(string,Ty,B), option(Ty,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_bytes(A,B,C)
   => ( bytes(A), map(B), option(bytes,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_get_bytes(A,B,C)
   : map(bytes,Ty,B)
   => ( bytes(A), map(bytes,Ty,B), option(Ty,C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

% TODO: More types

%! #### map_update

:- trust pred map_update_int(A,B,C,D)
   => ( option(int,A), map(B), gnd(C), map(D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_int(A,B,C,D)
   : map(int,Ty,B)
   => ( option(int,A), map(int,Ty,B), gnd(C), map(int,Ty,D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_mutez(A,B,C,D)
   => ( option(mutez,A), map(B), gnd(C), map(D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_mutez(A,B,C,D)
   : map(mutez,Ty,B)
   => ( option(mutez,A), map(mutez,Ty,B), gnd(C), map(mutez,Ty,D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_string(A,B,C,D)
   => ( option(string,A), map(B), gnd(C), map(D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_string(A,B,C,D)
   : map(string,Ty,B)
   => ( option(string,A), map(string,Ty,B), gnd(C), map(string,Ty,D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_bytes(A,B,C,D)
   => ( option(bytes,A), map(B), gnd(C), map(D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_bytes(A,B,C,D)
   : map(bytes,Ty,B)
   => ( option(bytes,A), map(bytes,Ty,B), gnd(C), map(bytes,Ty,D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_bool(A,B,C,D)
   => ( option(bool,A), map(B), gnd(C), map(D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_update_bool(A,B,C,D)
   : map(bool,Ty,B)
   => ( option(bool,A), map(bool,Ty,B), gnd(C), map(bool,Ty,D),
        size(lb,D,length(B)-1), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ##### map_insert

:- trust pred map_insert_int(A,B,C,D)
   => ( map(A), int(B), gnd(C), map(D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_int(A,B,C,D)
   : map(int,Ty,A)
   => ( map(int,Ty,A), int(B), gnd(C), map(int,Ty,D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_mutez(A,B,C,D)
   => ( map(A), mutez(B), gnd(C), map(D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_mutez(A,B,C,D)
   : map(mutez,Ty,A)
   => ( map(mutez,Ty,A), mutez(B), gnd(C), map(mutez,Ty,D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_string(A,B,C,D)
   => ( map(A), string(B), gnd(C), map(D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_string(A,B,C,D)
   : map(string,Ty,A)
   => ( map(string,Ty,A), string(B), gnd(C), map(string,Ty,D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_bytes(A,B,C,D)
   => ( map(A), bytes(B), gnd(C), map(D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_bytes(A,B,C,D)
   : map(bytes,Ty,A)
   => ( map(bytes,Ty,A), bytes(B), gnd(C), map(bytes,Ty,D),
        size(lb,D,length(A)), size(ub,D,length(A)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_bool(A,B,C,D)
   => ( map(A), bool(B), gnd(C), map(D),
        size(lb,D,length(B)), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_insert_bool(A,B,C,D)
   : map(bool,Ty,A)
   => ( map(bool,Ty,A), bool(B), gnd(C), map(bool,Ty,D),
        size(lb,D,length(B)), size(ub,D,length(B)+1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ##### map_erase

:- trust pred map_erase_int(A,B,D)
   => ( map(A), int(B), map(D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_int(A,B,D)
   : map(int,Ty,A)
   => ( map(int,Ty,A), int(B), map(int,Ty,D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_mutez(A,B,D)
   => ( map(A), mutez(B), map(D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_mutez(A,B,D)
   : map(mutez,Ty,A)
   => ( map(mutez,Ty,A), mutez(B), map(mutez,Ty,D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_string(A,B,D)
   => ( map(A), string(B), map(D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_string(A,B,D)
   : map(string,Ty,A)
   => ( map(string,Ty,A), string(B), map(string,Ty,D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_bytes(A,B,D)
   => ( map(A), bytes(B), map(D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_bytes(A,B,D)
   : map(bytes,Ty,A)
   => ( map(bytes,Ty,A), bytes(B), map(bytes,Ty,D),
        size(lb,D,length(A)-1), size(ub,D,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_bool(A,B,D)
   => ( map(A), bool(B), map(D),
        size(lb,D,length(B)-1), size(ub,D,length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred map_erase_bool(A,B,D)
   : map(bool,Ty,A)
   => ( map(bool,Ty,A), bool(B), map(bool,Ty,D),
        size(lb,D,length(B)-1), size(ub,D,length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

% TODO: More types

%! ### Timestamp Operations

:- trust pred add_timestamp(A,B,C)
   => ( int(A), int(B), timestamp(C), size(C,int(A)+int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred sub_timestamp(A,B,C)
   => ( int(A), int(B), int(C), size(C,int(A)-int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### String Operations

:- trust pred concat_string(A,B)
   => ( list(string,A), string(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred concat_string_pair(A,B,C)
   => ( string(A), string(B), string(C), size(C,length(A)+length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred slice_string(A,B,C,D)
   => ( nat(A), nat(B), string(C), option(string,D) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred string_size(A,B)
   => ( string(A), int(B), size(B,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Bytes Operations

:- trust pred concat_bytes(A,B)
   => ( list(bytes,A), bytes(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred concat_bytes_pair(A,B,C)
   => ( bytes(A), bytes(B), bytes(C), size(C,length(A)+length(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred slice_bytes(A,B,C,D)
   => ( nat(A), nat(B), bytes(C), option(bytes,D) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred bytes_size(A,B)
   => ( bytes(A), int(B), size(B,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Currency Operations

:- trust pred add_tez(A,B,C)
   => ( mutez(A), mutez(B), mutez(C), size(C,int(A)+int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred sub_tez(A,B,C)
   => ( mutez(A), mutez(B), mutez(C), size(C,int(A)-int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred mul_tez(A,B,C)
   => ( mutez(A), nat(B), mutez(C), size(C,int(A)*int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Boolean Operations

:- trust pred or(A,B,C)
   => ( bool(A), bool(B), bool(C) )
   + (not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred and(A,B,C)
   => ( bool(A), bool(B), bool(C) )
   + (not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred xor(A,B,C)
   => ( bool(A), bool(B), bool(C) )
   + (not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred not(A,B)
   => ( bool(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Integer Operations

:- trust pred isnat(A,B)
   => ( int(A), option(nat,B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred abs(A,B)
   => ( int(A), int(B), size(B,int(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred neg(A,B)
   => ( int(A), int(B), size(B,-int(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred int_nat(A,B)
   => ( int(A), int(B), size(B,int(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred add(A,B,C)
   => ( int(A), int(B), int(C), size(C,int(A)+int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred sub(A,B,C)
   => ( int(A), int(B), int(C), size(C,int(A)-int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred mul(A,B,C)
   => ( int(A), int(B), int(C), size(C,int(A)*int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred div_tez(A,B,C)
   => ( int(A), int(B), option(pair(int,int),C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred div(A,B,C)
   => ( int(A), int(B), option(pair(int,int),C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred lsl(A,B,C)
   => ( nat(A), nat(B), nat(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred lsr(A,B,C)
   => ( nat(A), nat(B), nat(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred logand(A,B,C)
   => ( nat(A), nat(B), nat(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred logor(A,B,C)
   => ( nat(A), nat(B), nat(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred logxor(A,B,C)
   => ( nat(A), nat(B), nat(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred lognot(A,B)
   => ( nat(A), nat(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Control

:- trust pred '$if'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$loop'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$loop_left'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$dip'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$exec'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$apply'(A)
   => michelson_type(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$lambda'
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred failwith(A) + fails.

%! ### Comparison

%! #### Compare

:- trust pred compare_tez(B,C,D)
   => ( mutez(B), mutez(C), int(D), size(ub,int(B)-int(C)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred compare_address(A,B,C)
   => ( address(A), address(B), int(C), size(lb,C,-1), size(ub,C,1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred compare_int(A,B,C)
   => ( int(A), int(B), int(C), size(C,int(A)-int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred compare_string(A,B,C)
   => ( string(A), string(B), int(C) )
   + ( not_fails, covered, is_det, cardinality(1, 1) ).

:- trust pred compare_timestamp(A,B,C)
   => ( timestamp(A), timestamp(B), int(C), size(C,int(A)-int(B)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Comparators

:- trust pred eq(A,B)
   => ( int(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred neq(A,B)
   => ( int(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred lt(A,B)
   => ( int(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred le(A,B)
   => ( int(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred gt(A,B)
   => ( int(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred ge(A,B)
   => ( int(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ### Packing

:- trust pred pack(A,B)
   => ( gnd(A), bytes(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred pack_string(A,B)
   => ( string(A), bytes(B), size(B,length(A)) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

% TODO: Fill

%! ### Protocol

:- trust pred address(A,B)
   => ( gnd(A), gnd(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred contract(A,B)
   => ( address(A), option(contract,B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred transfer_tokens(A,B,C,D)
   => ( gnd(A), gnd(B), gnd(C), gnd(D) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred implicit_account(A,B)
   => ( key_hash(A), contract(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred set_delegate(A,B)
   => ( option(A), gnd(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred balance(A)
   => ( mutez(A), size(lb,A,0), size(ub,A,2 ** 64-1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred now(A)
   => ( timestamp(A), size(lb,A,0), size(ub,A,2 ** 64 -1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred check_signature(A,B,C,D)
   => ( key(A), signature(B), bytes(C), bool(D) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred hash_key(A,B)
   => ( key(A), key_hash(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred source(A)
   => address(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred sender(A)
   => address(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred self(A)
   => contract(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred amount(A)
   => ( mutez(A), size(lb,A,0), size(ub,A,2 ** 64 -1) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$dig'(N)
   => int(N)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$dug'(N)
   => int(N)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$dipn'(N)
   => int(N)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$dropn'(A,B)
   => ( int(A), term(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred chain_id(A)
   => chain_idt(A)
   + ( not_fails, covered, is_det, cardinality(1,1) ).

%! ## Storage consuming

:- trust pred '$storage_diff_int'(A,B)
   => ( int(A), int(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$storage_diff_string'(A,B)
   => ( string(A), string(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$storage_diff_bool'(A,B)
   => ( bool(A), bool(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$storage_diff_mutez'(A,B)
   => ( mutez(A), mutez(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$storage_diff_unit'(A,B)
   => ( unit(A), unit(B) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$storage_diff_list'(A,B,C)
   => ( list(A), list(B), int(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$storage_diff_set'(A,B,C)
   => ( list(A), list(B), int(C) )
   + ( not_fails, covered, is_det, cardinality(1,1) ).

:- trust pred '$storage_diff_top'(A,B)
   + ( not_fails, covered, is_det, cardinality(1,1) ).
