:- module(trust_glb, [], [assertions, resdefs, predefres(res_steps)]).

%! \title trust_glb
%
% Tests whether the GLB of cost and size information is being inferred
% when reading trust assertions in resources.
%
% Predicate `p/3` calls two predicates whose code is not defined in
% this module, but for which two applicable `trust` assertions are
% provided (and an additional unapplicable assertion). The GLB of the
% sizes and costs (`max` for lb and `min` for ub) should be used in
% each case. Order of such assertions is modified for both examples in
% order to test that the behavior does not depend on the order of the
% assertions.

:- entry p(A,B,C) : ( int(A), var(B), var(C) ).

p(A,B,C) :-
    q(A,B),
    r(A,C).

:- impl_defined(q/2).

:- trust pred q(A,B)
   : ( int(A), var(B) )
   => ( int(A), int(B),
        size(B,int(A)) )
   + ( not_fails, is_det,
       cost(lb,steps,10), cost(ub,steps,10) ).

:- trust pred q(A,B)
   : ( num(A), var(B) )
   => ( num(A), int(B),
        size(lb,B,int(A)/2),
        size(ub,B,2*int(A)) )
   + ( not_fails, is_det,
       cost(lb,steps,0), cost(ub,steps,100) ).

:- trust pred q(A,B)
   : ( list(A), var(B) )
   => ( list(A), int(B) )
   + ( not_fails, is_det,
       cost(lb,steps,length(A)),
       cost(ub,steps,length(A)) ).

:- impl_defined(r/2).

:- trust pred r(A,B)
   : ( list(A), var(B) )
   => ( list(A), int(B) )
   + ( not_fails, is_det,
       cost(lb,steps,length(A)),
       cost(ub,steps,length(A)) ).

:- trust pred r(A,B)
   : ( num(A), var(B) )
   => ( num(A), int(B),
        size(lb,B,int(A)/2),
        size(ub,B,2*int(A)) )
   + ( not_fails, is_det,
       cost(lb,steps,0), cost(ub,steps,100) ).

:- trust pred r(A,B)
   : ( int(A), var(B) )
   => ( int(A), int(B),
        size(B,int(A)) )
   + ( not_fails, is_det,
       cost(lb,steps,10), cost(ub,steps,10) ).
