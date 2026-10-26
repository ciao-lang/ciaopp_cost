:- module(size_rel_basic_res, [generate_size_key/4], [assertions]).

:- doc(author, "Pedro L@'{o}pez").
:- doc(author, "Edison Mera (resources version)").

generate_size_key(Literal, LitNum, ArgNum, Key) :-
    (
        LitNum =:= 0 ->
        Key = $(0, ArgNum)
    ;
        Key = Literal/ArgNum
    ).
