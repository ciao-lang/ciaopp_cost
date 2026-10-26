:- module(arithm_opers_res,
        [
            exp/2,
            pow/3,
            logar/3,
            log/2,
            factorial/2
        ], [assertions, resources(inferres_decl)]).

:- doc(author, "Edison Mera").
:- doc(author, "V@'{i}ctor P@'{e}rez").

% Define aritmetic operations by using CIAO (iso) builtins.
% These were defined in math* but now are removed.

:- pred pow(Base, Exponent, Res)
   : ( number(Base), number(Exponent), var(Res) )
   => ( number(Base), number(Exponent), float(Res) )
   + ( not_fails, is_det, covered )
   # "Exponentiation. @var{Res} is @var{Base} raised to @var{Exponent}.".

pow(X, Y, Z) :- Z is X**Y.

:- pred exp(Base, Res)
   : ( number(Base), var(Res) )
   => ( number(Base), float(Res) )
   + ( not_fails, is_det, covered )
   # "Exponential. @var{Res} is e raised to @var{Exponent}.".

exp(X, Y) :- Y is exp(X).

:- pred log(Expr, Log)
   : ( number(Expr), var(Log) )
   => ( number(Expr), float(Log) )
   + ( not_fails, is_det, covered )
   # "Logarithm. @var{Log} is the natural logarithm of @var{Expr}.".

log(Expr, Log) :- Log is log(Expr).

:- pred logar(Base, Expr, Log)
   : ( number(Base), number(Expr), var(Res) )
   => ( number(Base), number(Expr), float(Res) )
   + ( not_fails, is_det, covered )
   # "Logarithm. @var{Log} is the logarithm in base @var{Base} of @var{Expr}.".

logar(Base, Expr, Log) :- Log is log(Expr) / log(Base).

:- pred factorial(X, F)
   : ( nnegint(X), var(F) )
   => ( nnegint(X), nnegint(F) )
   + ( not_fails, is_det, covered )
   # "Factorial. @var{F} is the factorial of @var{X}.".

factorial(0, 1) :- !.
factorial(N, F) :-
    N > 0,
    N1 is N - 1,
    factorial(N1, F1),
    F is F1 * N.
