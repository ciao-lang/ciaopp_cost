:- module(_, [decomp_arith_expr/4], [assertions]).

:- doc(author, "V@'{i}ctor P@'{e}rez").

%! \title Arithmetic Expressions Resources
%
% This module provides auxiliary predicates to process expressions
% which can be used in this algebraic library.
%
% TODO: In order to support a new arithmetic expression, include
% treatment in modules `normal_form_res` and `general_form_res` and
% documentation in `native_props`.
%

:- pred decomp_arith_expr(Expr, ExprV, Args0, Args1)
   : ( nonvar(Expr), var(ExprV), var(Args0), var(Args1) )
   => ( nonvar(Expr), nonvar(ExprV), list(Args0), list(var,Args1) )
   %% + ( not_fails, is_det )
   # "Decomposes arithmetic expression @var{Expr}, being @var{ExprV} a
     term with same functor and arity, but var subterms. @var{Args0}
     is the list of subterms of @var{Expr} and @var{Args1}, that of
     @var{ExprV}".

decomp_arith_expr(Expr, ExprV, Args0, Args1) :- arith_op(Expr), !,
    functor(Expr, F, A),
    functor(ExprV, F, A),
    Expr =.. [_|Args0],
    ExprV =.. [_|Args1].

arith_op(+_).
arith_op(-_).
arith_op(++_).
arith_op(--_).
arith_op(_+_).
arith_op(_-_).
arith_op(_*_).
arith_op(_/_).
arith_op(_**_).
arith_op(exp(_)).
arith_op(log(_,_)).
arith_op(log(_)).
arith_op(log2(_)).
arith_op(log10(_)).
arith_op(sqrt(_)).
arith_op(fact(_)).
arith_op(max(_,_)).
arith_op(min(_,_)).
arith_op(sum(_,_,_,_)).
arith_op(prod(_,_,_,_)).
arith_op(exp(_,_)).
arith_op(abs(_)).
