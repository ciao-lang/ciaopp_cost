:- package(_).

:- impl_defined(insert_/3).

:- trust pred insert_(A,B,C)
   : ( list(num,A), num(B), var(C) )
   => ( list(num,A), num(B), list(num,C),
        size(lb,C,length(A)), size(ub,C,length(A)+1) )
   + ( not_fails, is_det, cost(lb,giunif,1), cost(lb,gounif,2),
       cost(lb,nargs,3), cost(lb,steps,1), cost(lb,viunif,1),
       cost(lb,vounif,1), cost(ub,giunif,length(A)+1),
       cost(ub,gounif,2), cost(ub,nargs,3*length(A)+3),
       cost(ub,steps,length(A)+1), cost(ub,viunif,3*length(A)+3),
       cost(ub,vounif,length(A)+1) ).
