:- module(client, [main/3], [assertions, nativeprops, regtypes, resdefs]).

:- use_module(client_types,
        [options/1,
         byte/1,
         socket_stream/1,
         host/1,
         port/1]).

:- resource bits_received.
:- head_cost(ub, bits_received, 0).
:- literal_cost(ub, bits_received, 0).


:- entry main(Options, IBuf, OBuf) : options * list(byte) * var.

main([Host, Port], IBuf, OBuf) :-
    connect_socket(Host, Port, Stream),
    exchange_buffer(IBuf, Stream, OBuf),
    close_socket(Stream).

exchange_buffer([], _, []).
exchange_buffer([B|Bs], Id, [B0|Bs0]) :-
    exchange_byte(B, Id, B0),
    exchange_buffer(Bs, Id, Bs0).

%% SOCKET LIBRARY

:- impl_defined([connect_socket/3, close_socket/1, exchange_byte/3]).

:- trust pred connect_socket(Host, Port, Stream)
    : host * port * var
    => host * port * socket_stream
    + (not_fails, is_det, cost(ub, bits_received, 0)).

:- trust pred close_socket(Stream)
    : socket_stream => socket_stream
    + (not_fails, is_det, cost(ub, bits_received, 0)).

:- trust pred exchange_byte(X, Y, Z)
    : byte * socket_stream * var
    => byte * socket_stream * byte
    + (not_fails, is_det, cost(ub, bits_received, 8)).
