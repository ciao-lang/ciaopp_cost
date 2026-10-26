:- module(_, [
    bound/1,
    cost_type/1,
    static_cost_center/1,
    rel_t/1
], [assertions, regtypes]).

:- doc(title, "Types used by the cost analyses").

:- doc(module, "This module contains a set of regular types used in
   the @em{implementation} of the @apl{ciaopp} cost analyses. For types
   appearing in user assertions, see the @lib{native_props} library.").
:- doc(usage, "@tt{:- use_module(library(resdefs/resources_types))}

   or also as a package @tt{:- use_package(resdefs)}.").

:- regtype cost_type/1.
cost_type(sol(I)) :- nnegint(I).
cost_type(allsols).
cost_type(call).
cost_type(call_exit).
cost_type(call_fail).
cost_type(redo).
cost_type(redo_exit).
cost_type(redo_fail).

:- regtype static_cost_center(C) 
   # "@var{C} is a static cost center.".
static_cost_center(T) :- term(T).

:- regtype rel_t/1.
rel_t(abs).
rel_t(rel).

% MH: See also approx/1 (the user-level one) in native_props 
:- doc(bound/1,"The types of approximations (bounding) supported in size
   and cost analyses (see also @lib{resources_basic.pl}).
   @begin{itemize}
   @item @tt{upper}: an upper bound.
   @item @tt{lower}: a lower bound.
   @end{itemize}
").
:- regtype bound(X)
   # "@var{X} is a direction of approximation (upper or lower
     bound).".

bound(upper).
bound(lower).
