:- package(_).

:- use_package(assertions).
:- use_package(resdefs).

:- use_package(ciaopp_examples(resources_blockchain/instructions_semantics)).

:- use_module(ciaopp_examples(resources_blockchain/michelson_preds)).
:- use_module(ciaopp_examples(resources_blockchain/types)).

%! \title Carthage Cost Model
%
% Tezos cost model for Carthage (Protocol 6).
%

%! # Constants

%% allocation_weight := 2.

%% step_weight := 1.

%% read_base_weight := 100.

%% write_base_weight := 160.

%% byte_read_weight := 10.

%% byte_written_weight := 15.

%% rescaling_bits := 7.


%! # Resources Definitions

%! ## Storage

:- resource michelson_storage.

:- default_cost(ub, michelson_storage, 0).
:- default_cost(lb, michelson_storage, 0).
:- head_cost(ub, michelson_storage, 0).
:- head_cost(lb, michelson_storage, 0).
:- literal_cost(ub, michelson_storage, 0).
:- literal_cost(lb, michelson_storage, 0).
:- trust_default + cost(ub, michelson_storage, 0).
:- trust_default + cost(lb, michelson_storage, 0).

%! ## Gas

:- resource michelson_gas.

:- compound_resource(michelson_gas, 2 ** -7 * (
    michelson_allocations*2
    + michelson_steps
    + michelson_reads * 100
    + michelson_writes * 160
    + michelson_bytes_read * 10
    + michelson_bytes_written * 15
)).

:- default_cost(ub, michelson_gas, 0).
:- default_cost(lb, michelson_gas, 0).
:- head_cost(ub, michelson_gas, 0).
:- head_cost(lb, michelson_gas, 0).
:- literal_cost(ub, michelson_gas, 0).
:- literal_cost(lb, michelson_gas, 0).
:- trust_default + cost(ub, michelson_gas, 0).
:- trust_default + cost(lb, michelson_gas, 0).

%! ### Basic Resources

:- resource michelson_allocations.
:- resource michelson_steps.
:- resource michelson_reads.
:- resource michelson_writes.
:- resource michelson_bytes_read.
:- resource michelson_bytes_written.

:- default_cost(ub, michelson_steps, 0).
:- default_cost(lb, michelson_steps, 0).
:- head_cost(ub, michelson_steps, 0).
:- head_cost(lb, michelson_steps, 0).
:- literal_cost(ub, michelson_steps, 0).
:- literal_cost(lb, michelson_steps, 0).
:- trust_default + cost(ub, michelson_steps, 0).
:- trust_default + cost(lb, michelson_steps, 0).

:- default_cost(ub, michelson_allocations, 0).
:- default_cost(lb, michelson_allocations, 0).
:- head_cost(ub, michelson_allocations, 0).
:- head_cost(lb, michelson_allocations, 0).
:- literal_cost(ub, michelson_allocations, 0).
:- literal_cost(lb, michelson_allocations, 0).
:- trust_default + cost(ub, michelson_allocations, 0).
:- trust_default + cost(lb, michelson_allocations, 0).

:- default_cost(ub, michelson_reads, 0).
:- default_cost(lb, michelson_reads, 0).
:- head_cost(ub, michelson_reads, 0).
:- head_cost(lb, michelson_reads, 0).
:- literal_cost(ub, michelson_reads, 0).
:- literal_cost(lb, michelson_reads, 0).
:- trust_default + cost(ub, michelson_reads, 0).
:- trust_default + cost(lb, michelson_reads, 0).

:- default_cost(ub, michelson_writes, 0).
:- default_cost(lb, michelson_writes, 0).
:- head_cost(ub, michelson_writes, 0).
:- head_cost(lb, michelson_writes, 0).
:- literal_cost(ub, michelson_writes, 0).
:- literal_cost(lb, michelson_writes, 0).
:- trust_default + cost(ub, michelson_writes, 0).
:- trust_default + cost(lb, michelson_writes, 0).

:- default_cost(ub, michelson_bytes_read, 0).
:- default_cost(lb, michelson_bytes_read, 0).
:- head_cost(ub, michelson_bytes_read, 0).
:- head_cost(lb, michelson_bytes_read, 0).
:- literal_cost(ub, michelson_bytes_read, 0).
:- literal_cost(lb, michelson_bytes_read, 0).
:- trust_default + cost(ub, michelson_bytes_read, 0).
:- trust_default + cost(lb, michelson_bytes_read, 0).

:- default_cost(ub, michelson_bytes_written, 0).
:- default_cost(lb, michelson_bytes_written, 0).
:- head_cost(ub, michelson_bytes_written, 0).
:- head_cost(lb, michelson_bytes_written, 0).
:- literal_cost(ub, michelson_bytes_written, 0).
:- literal_cost(lb, michelson_bytes_written, 0).
:- trust_default + cost(ub, michelson_bytes_written, 0).
:- trust_default + cost(lb, michelson_bytes_written, 0).

%! # Predicates Assertions

%! ## Gas Consuming

%! ### Stack Ops

:- trust pred '$drop'(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$dup'
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$swap'
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$const'(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

%! ### Options

:- trust pred cons_some(E,F)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred cons_none(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$if_none'
   + ( cost(lb,michelson_steps,40), cost(ub,michelson_steps,40) ).

%! ### Pairs

:- trust pred '$cons_pair'
   + ( cost(ub, michelson_steps, 20), cost(lb, michelson_steps, 20) ).

:- trust pred '$car'
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$cdr'
   + ( cost(ub, michelson_steps, 20), cost(lb, michelson_steps, 20) ).

%! ### Unions

:- trust pred left(A,B)
   + ( cost(ub, michelson_steps, 20), cost(lb, michelson_steps, 20) ).

:- trust pred right(A,B)
   + ( cost(ub, michelson_steps, 20), cost(lb, michelson_steps, 20) ).

:- trust pred '$if_left'
   + ( cost(lb,michelson_steps,40), cost(ub,michelson_steps,40) ).

%! ### Lists

:- trust pred cons(A,B,C)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred nil(L)
   + ( cost(ub, michelson_steps, 20), cost(lb, michelson_steps, 20) ).

:- trust pred '$if_cons'
   + ( cost(lb,michelson_steps,40), cost(ub,michelson_steps,40) ).

:- trust pred '$list_iter'(L)
   + ( cost(lb,michelson_steps,60 * length(L) + 40),
       cost(ub,michelson_steps,60 * length(L) + 40) ).

:- trust pred '$list_map'(L)
   + ( cost(lb,michelson_steps,80 * length(L) + 60),
       cost(ub,michelson_steps,80 * length(L) + 60) ).

:- trust pred '$map'
   + ( cost(lb,michelson_steps,80), cost(ub,michelson_steps,80) ).

:- trust pred '$map_end'
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred list_size(A, B)
   + ( cost(lb,michelson_steps,10 * (length(A) + 1)),
       cost(ub,michelson_steps,10 * (length(A) + 1)) ).

:- trust pred '$iter'
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred '$iter_end'
   + ( cost(lb,michelson_steps,40), cost(ub,michelson_steps,40) ).

%! ### Sets

:- trust pred empty_set(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$set_to_list'(A)
   + ( cost(lb,michelson_steps,40*length(A)),
       cost(ub,michelson_steps,40*length(A)) ).

:- trust pred '$set_iter'(L)
   + ( cost(lb,michelson_steps,100 * length(L) + 40),
       cost(ub,michelson_steps,100 * length(L) + 40) ).

:- trust pred set_size(A,B)
   + ( cost(ub,michelson_steps,20), cost(lb,michelson_steps,20) ).

%! #### set_mem

:- trust pred set_mem_mutez(A,B,C)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_mem_bool(A,B,C)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_mem_int(A,B,C)
   + ( cost(ub,michelson_steps,
            (log2(int(A))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(int(A))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_mem_string(A,B,C)
   + ( cost(ub,michelson_steps,
            (log2(length(A))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(A))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_mem_bytes(A,B,C)
   + ( cost(ub,michelson_steps,
            (log2(length(A))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(A))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

% TODO: More types

%! #### set_update

:- trust pred set_update_mutez(A,B,C,D)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_update_bool(A,B,C,D)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_update_int(A,B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_update_string(A,B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_update_bytes(A,B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

%! ##### set_insert

:- trust pred set_insert_mutez(B,C,D)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_insert_bool(B,C,D)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_insert_int(B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_insert_string(B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_insert_bytes(B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

%! ##### set_erase

:- trust pred set_erase_mutez(B,C,D)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_erase_bool(B,C,D)
   + ( cost(ub,michelson_steps,2*log2(length(B))*(1+8/82)),
       cost(lb,michelson_steps,2*log2(length(B))*(1+8/82)) ).

:- trust pred set_erase_int(B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_erase_string(B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

:- trust pred set_erase_bytes(B,C,D)
   + ( cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))),
       cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/41+2*log2(length(B))) ).

% TODO: More types

%! ### Maps

:- trust pred empty_map(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$map_to_list'(A)
   + ( cost(lb,michelson_steps,40*length(A)),
       cost(ub,michelson_steps,40*length(A)) ).

:- trust pred '$map_map'(M)
   + ( cost(lb,michelson_steps,120 * length(L) + 60),
       cost(ub,michelson_steps,120 * length(L) + 60) ).

:- trust pred '$map_iter'(M)
   + ( cost(lb,michelson_steps,100 * length(L) + 40),
       cost(ub,michelson_steps,100 * length(L) + 40) ).

:- trust pred map_size(A,B)
   + ( cost(ub,michelson_steps,20), cost(lb,michelson_steps,20) ).

%! #### map_mem

:- trust pred map_mem_int(A,B,C)
   + ( cost(lb,michelson_steps,
            ((log2(int(A))/8+1)*log2(length(B))/35+2*log2(length(B)))),
       cost(ub,michelson_steps,
            ((log2(int(A))/8+1)*log2(length(B))/35+2*log2(length(B)))) ).

:- trust pred map_mem_mutez(A,B,C)
   + ( cost(lb,michelson_steps,2*log2(length(B))*(1+8/70)),
       cost(ub,michelson_steps,2*log2(length(B))*(1+8/70)) ).

:- trust pred map_mem_bool(A,B,C)
   + ( cost(lb,michelson_steps,2*log2(length(B))*(1+8/70)),
       cost(ub,michelson_steps,2*log2(length(B))*(1+8/70)) ).

:- trust pred map_mem_string(A,B,C)
   + ( cost(lb,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))),
       cost(ub,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))) ).

:- trust pred map_mem_bytes(A,B,C)
   + ( cost(lb,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))),
       cost(ub,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))) ).

% TODO: More types

%! #### map_get

:- trust pred map_get_int(A,B,C)
   + ( cost(lb,michelson_steps,
            ((log2(int(A))/8+1)*log2(length(B))/35+2*log2(length(B)))),
       cost(ub,michelson_steps,
            ((log2(int(A))/8+1)*log2(length(B))/35+2*log2(length(B)))) ).

:- trust pred map_get_mutez(A,B,C)
   + ( cost(lb,michelson_steps,2*log2(length(B))*(1+8/70)),
       cost(ub,michelson_steps,2*log2(length(B))*(1+8/70)) ).

:- trust pred map_get_bool(A,B,C)
   + ( cost(lb,michelson_steps,2*log2(length(B))*(1+8/70)),
       cost(ub,michelson_steps,2*log2(length(B))*(1+8/70)) ).

:- trust pred map_get_string(A,B,C)
   + ( cost(lb,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))),
       cost(ub,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))) ).

:- trust pred map_get_bytes(A,B,C)
   + ( cost(lb,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))),
       cost(ub,michelson_steps,
            ((log2(length(A))/8+1)*log2(length(B))/35+2*log2(length(B)))) ).

% TODO: More types

%! #### map_update

:- trust pred map_update_int(A,B,C,D)
   + ( cost(lb,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/19 + 2*log2(length(B))),
       cost(ub,michelson_steps,
            (log2(int(C))/8+1)*log2(length(B))/19 + 2*log2(length(B))) ).

:- trust pred map_update_mutez(A,B,C,D)
   + ( cost(lb,michelson_steps,2*log2(length(B))*(1+8/38)),
       cost(ub,michelson_steps,2*log2(length(B))*(1+8/38)) ).

:- trust pred map_update_string(A,B,C,D)
   + ( cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/19 + 2*log2(length(B))),
       cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/19 + 2*log2(length(B))) ).

:- trust pred map_update_bytes(A,B,C,D)
   + ( cost(lb,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/19 + 2*log2(length(B))),
       cost(ub,michelson_steps,
            (log2(length(C))/8+1)*log2(length(B))/19 + 2*log2(length(B))) ).

:- trust pred map_update_bool(A,B,C,D)
   + ( cost(lb,michelson_steps,2*log2(length(B))*(1+8/38)),
       cost(ub,michelson_steps,2*log2(length(B))*(1+8/38)) ).

%! ##### map_insert

:- trust pred map_insert_int(A,B,C,D)
   + ( cost(lb,michelson_steps,
            (log2(int(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))),
       cost(ub,michelson_steps,
            (log2(int(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))) ).

:- trust pred map_insert_mutez(A,B,C,D)
   + ( cost(lb,michelson_steps,2*log2(length(A))*(1+8/38)),
       cost(ub,michelson_steps,2*log2(length(A))*(1+8/38)) ).

:- trust pred map_insert_string(A,B,C,D)
   + ( cost(lb,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))),
       cost(ub,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))) ).

:- trust pred map_insert_bytes(A,B,C,D)
   + ( cost(lb,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))),
       cost(ub,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))) ).

:- trust pred map_insert_bool(A,B,C,D)
   + ( cost(lb,michelson_steps,2*log2(length(A))*(1+8/38)),
       cost(ub,michelson_steps,2*log2(length(A))*(1+8/38)) ).

%! ##### map_erase

:- trust pred map_erase_int(A,B,D)
   + ( cost(lb,michelson_steps,
            (log2(int(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))),
       cost(ub,michelson_steps,
            (log2(int(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))) ).

:- trust pred map_erase_mutez(A,B,D)
   + ( cost(lb,michelson_steps,2*log2(length(A))*(1+8/38)),
       cost(ub,michelson_steps,2*log2(length(A))*(1+8/38)) ).

:- trust pred map_erase_string(A,B,D)
   + ( cost(lb,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))),
       cost(ub,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))) ).

:- trust pred map_erase_bytes(A,B,D)
   + ( cost(lb,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))),
       cost(ub,michelson_steps,
            (log2(length(B))/8+1)*log2(length(A))/19 + 2*log2(length(A))) ).

:- trust pred map_erase_bool(A,B,D)
   + ( cost(lb,michelson_steps,2*log2(length(A))*(1+8/38)),
       cost(ub,michelson_steps,2*log2(length(A))*(1+8/38)) ).

% TODO: More types

%! ### Timestamp Operations

:- trust pred add_timestamp(A,B,C)
   + ( cost(lb,michelson_steps,(log2(max(int(A),int(B)))+25304)/248),
       cost(ub,michelson_steps,(log2(max(int(A),int(B)))+25304)/248) ).

:- trust pred sub_timestamp(A,B,C)
   + ( cost(lb,michelson_steps,(log2(max(int(A),int(B)))+25304)/248),
       cost(ub,michelson_steps,(log2(max(int(A),int(B)))+25304)/248) ).

%! ### String Operations

:- trust pred concat_string(A,B)
   + ( cost(lb,michelson_steps,(length(A)+1)*30),
       cost(ub,michelson_steps,(length(A)+1)*30) ).

:- trust pred concat_string_pair(A,B,C)
   + ( cost(lb,michelson_steps,(length(A)+1)*30),
       cost(ub,michelson_steps,(length(A)+1)*30) ).

:- trust pred slice_string(A,B,C,D)
   + ( cost(lb,michelson_steps,80), cost(ub,michelson_steps,80 + int(B)/35) ).

:- trust pred string_size(A,B)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

%! ### Bytes Operations

:- trust pred concat_bytes(A,B)
   + ( cost(lb,michelson_steps,(length(A)+1)*30),
       cost(ub,michelson_steps,(length(A)+1)*30) ).

:- trust pred concat_bytes_pair(A,B,C)
   + ( cost(lb,michelson_steps,(length(A)+1)*30),
       cost(ub,michelson_steps,(length(A)+1)*30) ).

:- trust pred slice_bytes(A,B,C,D)
   + ( cost(lb,michelson_steps,80), cost(ub,michelson_steps,80 + int(B)/35) ).

:- trust pred bytes_size(A,B)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

%! ### Currency Operations

:- trust pred add_tez(A,B,C)
   + ( cost(lb,michelson_steps,122),
       cost(ub,michelson_steps,122) ).

:- trust pred sub_tez(A,B,C)
   + ( cost(lb,michelson_steps,122),
       cost(ub,michelson_steps,122) ).

:- trust pred mul_tez(A,B,C)
   + ( cost(lb,michelson_steps,162),
       cost(ub,michelson_steps,162) ).

%! ### Boolean Operations

:- trust pred or(A,B,C)
   + (cost(lb,michelson_steps,20),cost(ub,michelson_steps,20) ).

:- trust pred and(A,B,C)
   + (cost(lb,michelson_steps,20),cost(ub,michelson_steps,20) ).

:- trust pred xor(A,B,C)
   + (cost(lb,michelson_steps,20),cost(ub,michelson_steps,20) ).

:- trust pred not(A,B)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

%! ### Integer Operations

:- trust pred isnat(A,B)
   + ( cost(lb,michelson_steps,(log2(int(A))+34168)/280),
       cost(ub,michelson_steps,(log2(int(A))+34168)/280) ).

:- trust pred abs(A,B)
   + ( cost(lb,michelson_steps,(log2(int(A))+34168)/280),
       cost(ub,michelson_steps,(log2(int(A))+34168)/280) ).

:- trust pred neg(A,B)
   + ( cost(lb,michelson_steps,(log2(int(A))+34168)/280),
       cost(ub,michelson_steps,(log2(int(A))+34168)/280) ).

:- trust pred int_nat(A,B)
   + ( cost(lb,michelson_steps,(log2(int(A))+34168)/280),
       cost(ub,michelson_steps,(log2(int(A))+34168)/280) ).

:- trust pred add(A,B,C)
   + ( cost(lb,michelson_steps,(log2(max(int(A),int(B)))+25304)/248),
       cost(ub,michelson_steps,(log2(max(int(A),int(B)))+25304)/248) ).

:- trust pred sub(A,B,C)
   + ( cost(lb,michelson_steps,(log2(max(int(A),int(B)))+25304)/248),
       cost(ub,michelson_steps,(log2(max(int(A),int(B)))+25304)/248) ).

:- trust pred mul(A,B,C)
   + ( cost(lb,michelson_steps,102 +
            (log2(max(int(A),int(B)))+8)*log2(log2(max(int(A),int(B)))/8+1)/24),
       cost(ub,michelson_steps,102 +
            (log2(max(int(A),int(B)))+8)*log2(log2(max(int(A),int(B)))/8+1)/24) ).

:- trust pred div_tez(A,B,C)
   + ( cost(lb,michelson_steps,142),
       cost(ub,michelson_steps,40+log2(int(B))*(log2(int(A))-log2(int(B)))) ).

:- trust pred div(A,B,C)
   + ( cost(lb,michelson_steps,102),
       cost(ub,michelson_steps,log2(int(B))*(log2(int(A))-log2(int(B)))) ).

:- trust pred lsl(A,B,C)
   + ( cost(lb,michelson_steps,60),
       cost(ub,michelson_steps,60) ).

:- trust pred lsr(A,B,C)
   + ( cost(lb,michelson_steps,60),
       cost(ub,michelson_steps,60) ).

:- trust pred logand(A,B,C)
   + ( cost(lb,michelson_steps,102 + (log2(max(int(A),int(B)))/8 + 1) / 35),
       cost(ub,michelson_steps,102 + (log2(max(int(A),int(B)))/8 + 1) / 35) ).

:- trust pred logor(A,B,C)
   + ( cost(lb,michelson_steps,102 + (log2(max(int(A),int(B)))/8 + 1) / 35),
       cost(ub,michelson_steps,102 + (log2(max(int(A),int(B)))/8 + 1) / 35) ).

:- trust pred logxor(A,B,C)
   + ( cost(lb,michelson_steps,102 + (log2(max(int(A),int(B)))/8 + 1) / 35),
       cost(ub,michelson_steps,102 + (log2(max(int(A),int(B)))/8 + 1) / 35) ).

:- trust pred lognot(A,B)
   + ( cost(lb,michelson_steps,102 + (1+log2(int(A))/8)/10),
       cost(ub,michelson_steps,102 + (1+log2(int(A))/8)/10) ).

%! ### Control

:- trust pred '$if'
   + ( cost(lb,michelson_steps,40), cost(ub,michelson_steps,40) ).

:- trust pred '$loop'
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred '$loop_left'
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred '$dip'
   + ( cost(lb,michelson_steps,40), cost(ub,michelson_steps,40) ).

:- trust pred '$exec'
   + ( cost(lb,michelson_steps,20),
       cost(ub,michelson_steps,20) ).

:- trust pred '$apply'(A)
   + ( cost(lb,michelson_steps,2 ** 7 ),
       cost(ub,michelson_steps,2 ** 7),
       cost(lb,michelson_allocations,9* 2 ** 7),
       cost(ub,michelson_allocations,9* 2 ** 7) ).

:- trust pred '$lambda'
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred failwith(A) + fails.

%! ### Comparison

%! #### Compare

:- trust pred compare_tez(B,C,D)
   + ( cost(ub,michelson_steps,60), cost(lb,michelson_steps,60) ).

:- trust pred compare_address(A,B,C)
   + ( cost(ub,michelson_steps,60), cost(lb,michelson_steps,60) ).

:- trust pred compare_int(A,B,C)
   + ( cost(lb,michelson_steps,102 + (1 + log2(min(int(A),int(B)))/8) / 41),
       cost(ub,michelson_steps,102 + (1 + log2(min(int(A),int(B)))/8) / 41) ).

:- trust pred compare_string(A,B,C)
   + ( cost(lb, michelson_steps, 60 + 2 * min(length(A), length(B)) / 123),
       cost(ub, michelson_steps, 60 + 2 * min(length(A), length(B)) / 123) ).

:- trust pred compare_timestamp(A,B,C)
   + ( cost(lb,michelson_steps,102 + (1 + log2(min(int(A),int(B)))/8) / 41),
       cost(ub,michelson_steps,102 + (1 + log2(min(int(A),int(B)))/8) / 41) ).

%! ### Comparators

:- trust pred eq(A,B)
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred neq(A,B)
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred lt(A,B)
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred le(A,B)
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred gt(A,B)
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred ge(A,B)
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

%! ### Packing

:- trust pred pack(A,B)
   + ( cost(lb,michelson_allocations,0),
       cost(ub,michelson_allocations,100) ).

:- trust pred pack_string(A,B)
   + ( cost(lb,michelson_allocations,length(A) * 16 + 1904),
       cost(ub,michelson_allocations,length(A) * 16 + 1904) ).

% TODO: Fill

%! ### Protocol

:- trust pred address(A,B)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred contract(A,B)
   + ( cost(lb,michelson_steps,1280000),
       cost(ub,michelson_steps,1280000) ).

:- trust pred transfer_tokens(A,B,C,D)
   + ( cost(lb,michelson_steps,1280), cost(ub,michelson_steps,1280) ).

:- trust pred implicit_account(A,B)
   + ( cost(lb,michelson_steps,20),
       cost(ub,michelson_steps,20) ).

:- trust pred set_delegate(A,B)
   + ( cost(ub,michelson_steps,10* 2 ** 7),
       cost(lb,michelson_steps,10* 2 ** 7) ).

:- trust pred balance(A)
   + ( cost(lb,michelson_steps,20),
       cost(ub,michelson_steps,20) ).

:- trust pred now(A)
   + ( cost(lb,michelson_steps,20),
       cost(ub,michelson_steps,20) ).

:- trust pred check_signature(A,B,C,D)
   + ( cost(lb,michelson_steps,20684+2*length(C)/5),
       cost(ub,michelson_steps,73728+2*length(C)/5) ).

:- trust pred hash_key(A,B)
   + ( cost(lb,michelson_steps,60), cost(ub,michelson_steps,60) ).

:- trust pred source(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred sender(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred self(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred amount(A)
   + ( cost(lb,michelson_steps,20), cost(ub,michelson_steps,20) ).

:- trust pred '$dig'(N)
   + ( cost(lb,michelson_steps,13*int(N)/8+40),
       cost(ub,michelson_steps,13*int(N)/8+40) ).

:- trust pred '$dug'(N)
   + ( cost(lb,michelson_steps,13*int(N)/8+40),
       cost(ub,michelson_steps,13*int(N)/8+40) ).

:- trust pred '$dipn'(N)
   + ( cost(lb,michelson_steps,13*int(N)/8+40),
       cost(ub,michelson_steps,13*int(N)/8+40) ).

:- trust pred '$dropn'(A,B)
   + ( cost(lb,michelson_steps,13*int(A)/8+40),
       cost(ub,michelson_steps,13*int(A)/8+40) ).

:- trust pred chain_id(A)
   + ( cost(lb,michelson_steps,2 ** 7), cost(ub,michelson_steps,2 ** 7) ).

%! ## Storage consuming

:- trust pred '$storage_diff_int'(A,B)
   + ( cost(lb,michelson_storage,log(256,int(B))-log(256,int(A))),
       cost(ub,michelson_storage,log(256,int(B))-log(256,int(A))) ).

:- trust pred '$storage_diff_string'(A,B)
   + ( cost(lb,michelson_storage,length(A)-length(B)),
       cost(ub,michelson_storage,length(A)-length(B)) ).

:- trust pred '$storage_diff_list'(A,B,C)
   + ( cost(lb,michelson_storage,(length(A)-length(B))*int(C)),
       cost(ub,michelson_storage,(length(A)-length(B))*int(C)) ).

:- trust pred '$storage_diff_set'(A,B,C)
   + ( cost(lb,michelson_storage,(length(A)-length(B))*int(C)),
       cost(ub,michelson_storage,(length(A)-length(B))*int(C)) ).

:- trust pred '$storage_diff_top'(A,B)
   + ( cost(lb,michelson_storage,0), cost(ub,michelson_storage,inf) ).
