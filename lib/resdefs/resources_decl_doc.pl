:- use_package(library(resdefs/resources_decl)).
:- use_package(library(regtypes)).
:- use_module(library(assertions/native_props)).
:- use_module(library(assertions/c_itf_props),[filename/1]).
:- doc(nodoc,assertions).
:- doc(nodoc,assertions_basic).
:- doc(nodoc,regtypes).
:- doc(nodoc,nativeprops).
:- doc(nodoc,basicmodes).
:- doc(nodoc,argnames).
:- doc(filetype, package).

:- doc(hide,['$def$ru'/1, '$def$gru'/1]).

:- doc(title, "Defining cost models").

%% TODO: MH: In the example below, in the summarized version, please
%% check that what I say about the default values is true

:- doc(module, "The @apl{ciaopp} cost analyzer is parametric
   w.r.t. resources, cost models, approximations (e.g., lower or upper
   bounds, or asymptotic complexity), notions of cost (e.g., standard
   cost or accumulated cost), and execution models (e.g., sequential
   or parallel execution). This package provides a set of declarations
   that are used to instantiate the parameters of the general
   framework in order to obtain specialized cost analyzers for a wide
   range of resources and platforms. A resource is a numerical
   property whose usage is tracked throughout the execution of a piece
   of code by the cost analysis.  Examples are execution steps,
   procedure calls, time spent, bytes sent over a wire, files left
   open, accesses to a database, monetary units spent, disk space
   used, memory usage, energy consumed, etc. Directives and assertions
   are used to define the resources of interest, including compound
   resources, and the usage that basic elements of the language make
   of such resources. This constitutes the @index{cost model}. The
   user gives a name (such as, e.g., @tt{bytes_sent}) to a resource,
   by using the @tt{resource} directive, and then defines the cost
   model by using the @tt{head_cost} and @tt{literal_cost} directives,
   and @concept{trust assertions} (as well as other directives for
   expressing default costs). The system includes a number of
   libraries which provide predefined resources, and new resources can
   be defined by means of these directives.

   Given an input program and a cost model, the (specialized) analyzer
   then infers, for each procedure, safe resource usage functions that
   depend on data sizes and possibly other parameters. Both the
   resource usage expressions inferred and those appearing in the cost
   models can include e.g., polynomial, summation, exponential, and
   logarithmic, as well as multi-variable functions.

   As an example, the following package defines the cost model to
   infer upper and lower bounds on the resolution (computation) steps
   performed by all predicates in the program:

   @includecode{res_steps/res_steps}

   Some of the declarations above just state otherwise default values,
   so it actually suffices to state: 

   @begin{verbatim}
:- package(res_steps).
:- use_package(resdefs).

:- resource(steps).

:- head_cost(ub, steps, 1).
:- head_cost(lb, steps, 1).

:- literal_cost(ub, steps, 0).
:- literal_cost(lb, steps, 0).
   @end{verbatim}

   As another example, the following file defines a cost model for
   tracking the number of arguments passed in all calls to all
   predicates during an execution.

@includecode{predefres/res_nargs/res_nargs}

   Where file @tt{res_nargs_res} contains the definition of
   @tt{f_nargs}:

@includecode{res_nargs/res_nargs_res}

   For other examples, see the examples directory of the cost analysis
   distribution and the tutorial(s).

@section{Using trust assertions for defining resource usage}

   In addition to the global directives commented above and defined
   below, the individual resource usage of a particular program
   element (predicate, external call, built-in, etc.) can declared
   using Ciao @concept{trust assertions}.  While the cost analysis
   will try to infer the cost of all elements, trust assertions can be
   used for example to define the resource usage of built-ins,
   externally defined predicates, other predicates for which the
   source may not be available, etc., or to guide the cost analysis if
   the cost inferred is not precise enough.  For example, the
   following declaration:

   @begin{verbatim}
:- trust comp p(X,Y) : (list(X), var(Y)) + cost(ub,foo,length(X)+2). 

p(X,Y) :- ...
   @end{verbatim}

   states that if @pred{p/2} is called with the first argument
   instantiated to a list and the second argument a variable, then
   @tt{length(X)+2} should be taken as an upper bound on the
   usage that a call to @pred{p/2} makes of resource @tt{foo}.

   Note that the classes of properties that should be used in these
   assertions may sometimes vary depending on the capabilities of the
   particular cost analysis that is being used.

").

:- doc(usage, "@tt{:- use_package(resdefs).} or @tt{:- module(...,...,[resdefs]).}").

:- doc(section,"Defining resources").

:- decl resource(ResourceID) : resource_id # "This directive declares
   a new resource, named @var{ResourceID}, whose cost will be inferred
   by the @apl{ciaopp} cost analysis.

   For example, the following declaration defines a new resource
   @tt{foo}:

   @begin{verbatim}
:- resource foo.
   @end{verbatim}

   The following declaration defines a new parametric resource, the
   number of calls to predicate @var{Pred}:

   @begin{verbatim}
:- resource ncalls(Pred).
   @end{verbatim}
   
".

% TODO. PLG for future work.
% :- resource <resource_id_schema>,
% where <resource_id_schema> is an expression that generates the
% concrete resource identifiers that can appear in cost properties.
% For example, ncalls_sch, generates ncalls(p/1), ..., ncalls(p/n) for
% all predicates in the program. <resource_id_schema> can also be a
% type definition, which can generate concrete terms.


:- decl head_cost(Approx,Resource,DeltaCost) : approx * resource_id * num.
% TODO: This is not a cgoal, but a closure.
:- decl head_cost(Approx,Resource,DeltaCost) : approx * resource_id * cgoal.

:- doc(head_cost(Approx,Resource,DeltaCost), "This directive can be
   used to describe how predicates in general update the value for
   those resources that are applicable only to predicate heads, such
   as counting the number of arguments passed or total computation
   (resolution) steps. @var{DeltaCost} can be either a number or a
   predicate name. In the latter case, the definition of
   @var{DeltaCost} is provided by means of a user-defined (or
   imported) predicate, written in the source language, and which will
   be called by the analyzer when the clause head is analyzed.
   @var{DeltaCost} computes/provides an approximation, according to
   @var{Approx} (e.g., upper or lower bounds), of the amount of
   resource @var{Resource} used upon entering predicates. More
   examples of the use of @tt{head_cost} include expressing the cost
   of performing the receiving side of a procedure call (e.g., loading
   registers from the stack, the cost of unifying the arguments passed
   into the predicate with the terms in the head of a clause, etc.).

   For example, the following declarations define a lower bound of 10
   and state that the upper bound will be the result of calling
   @tt{foo_hc_ub} for the resource @tt{foo} (which should be defined
   using @decl{resource/1}):

   @begin{verbatim}
:- head_cost(lb,foo,10).
:- head_cost(ub,foo,foo_hc_ub).
   @end{verbatim}

   If no @decl{head_cost/3} declaration is provided, the default head
   cost will have a lower bound of 0 and an upper bound of infinite.
").

:- decl literal_cost(Approx,Resource,LitDeltaCost) : approx * resource_id * num.
% TODO: This is not a cgoal, but a closure.
:- decl literal_cost(Approx,Resource,LitDeltaCost) : approx * resource_id * cgoal.

:- doc(literal_cost(Approx,Resource, LitDeltaCost), "This directive
   can be used to describe how predicate bodies update the value of
   certain resources which are applicable only to body literals (such
   as, for example, number of unifications). @var{LitDeltaCost} can be
   either a number or a predicate name. In the latter case, the
   definition of @var{LitDeltaCost} is provided by means of a
   user-defined (or imported) predicate, written in the source
   language, and which will be called by the analyzer when the body
   literals of different predicates are analyzed. @var{LitDeltaCost}
   computes/provides an approximation, according to @var{Approx}
   (e.g., upper or lower bounds), of the amount of resource
   @var{Resource} used when performing a call in the body of a clause.
   More examples of the use of @tt{literal_cost} include expressing
   the cost of performing the calling side of a procedure call (e.g.,
   loading registers into the stack or re-arrange registers for the
   call, the cost of creating and pointing to the arguments passed to
   the call, etc.).

   For example, the following declarations define an upper bound of
   100 and state that the lower bound will be the result of calling
   @tt{foo_lc_lb} for resource @tt{foo} (which should be defined using
   @decl{resource/1}):

   @begin{verbatim}
:- literal_cost(lb,foo,foo_lc_lb).
:- literal_cost(ub,foo,100).
   @end{verbatim}

   If no @decl{literal_cost/3} declaration is provided, the default cost
   will have a lower bound of 0 and an upper bound of infinite.
").

% TODO: Explain better the difference between trust_default and default_cost!
% TODO: MH: trust_default should in any case be trust_default_cost (i.e., mention cost)?
%  Directive to configure default costs for builtins or library predicates
%  in the analyzer
% TODO: MH: this should be documented with a decl assertion, but we
% need to define a type for the body, or decide another syntax.
% TODO: Invent new default assertion format?

:- doc(trust_default(Prop), "This assertion can be used to provide a
   default upper or lower bound (depending on the value of
   @var{Approx}) on the usage made of the given resource by calls to
   predicates for which there is no other cost information available.
   This can occur for example if the code is not available (e.g., some
   built-ins, external predicates, etc.) @em{and} there is no trust
   declaration providing a relevant cost for that particular
   predicate.

   For example, the following declaration defines a default lower
   bound of 10 and a default upper bound of 100 for the resource
   @tt{foo} (which should be defined using @decl{resource/1}):

   @begin{verbatim}
:- trust_default + ( cost(lb, foo, 10), cost(ub, foo, 100) ).
   @end{verbatim}

").

% TODO: Explain better the difference between trust_default and default_cost!
%  Directive to configure default initial values for resources.
% TODO: MH: this should be documented with a decl assertion, but we
% need to define a type for the body, or decide another syntax.
:- doc(default_cost(Resource,Approx,Default), "This assertion can be
   used to provide a default upper or lower bound (depending on the
   value of @var{Approx}) on the usage made of the given resource
   @var{Resource}. When no cost information is available to the
   analysis, it will use the value @var{Default}.

   For example, the following declarations define a lower bound of 10
   and an upper bound of 100 for resource @tt{foo} (which should be
   defined using @decl{resource/1}):

   @begin{verbatim}
:- default_cost(foo, lb, 10).
:- default_cost(foo, ub, 100).
   @end{verbatim}
").

:- decl compound_resource(Resource, Definition) : resource_id * list(resource_id).
:- decl compound_resource(Resource, Definition) : resource_id * cost_expression.

:- doc(compound_resource(Resource, Definition), "This directive
   declares a new compound resource @var{Resource}, whose cost will
   depend on that of other resources, which can themselves be compound
   or not.

   A compound resource can be defined by providing a list of its
   component resources. In this case, the cost of resource
   @var{Resource} will be the dot product if the vector given by the
   list of resources in @var{Definition} and a vector of constants,
   which will typically be platform-dependent. If no such vector of
   constants is provided, the sum of the cost of the component
   resources is taken.

   A compound resource can be also expressed using a cost expression
   (see @pred{cost_expression/1}). The cost of resource @var{Resource}
   will be given by the result of replacing each resource name in
   @var{Expr} by the cost inferred by the analysis for such resource.

   For example, the following assertions define two compound
   resources, @tt{bar1} and @tt{bar2}.

   @begin{verbatim}
:- compound_resource(bar1, [foo1,foo2]).
:- compound_resource(bar2, bar1**2 * log(foo3)).
   @end{verbatim}

   Note that it is not possible to define a compound resource
   recursively.
").


:- decl platform_constants(Platform, Resource, Definition) : platform_id * resource_id * list(num)

   # "This directive allows providing a @var{Vector} of
     platform-dependent constants for a given @var{Platform} for
     @var{Resource}.

   @begin{verbatim}
:- platform_constants('LINUXi86_64', exectime_hlm_52, [68.68,85.52,298.65]).
   @end{verbatim}
". 

:- decl platform_constants(Platform, Resource, Approximation, Definition) : platform_id * resource_id * approx * list(num)

   # "This directive allows providing a @var{Vector} of
     platform-dependent constants for a given @var{Platform}, 
     @var{Resource}, and @var{Approximation}.

   @begin{verbatim}
:- platform_constants('LINUXi86_64', exectime_hlm_52, lb, [68.68,85.52,298.65]).
   @end{verbatim}
". 

:- regtype platform_id(X) # "@var{X} is a platform identifier.".

platform_id(X) :- atm(X).

:- decl platform(Platform) : platform_id

   # "This directive declares the @var{Platform} to be used by the cost
     analysis.".


% TODO: MH: Better :- static_cost_center(steps,is_prime:factorial/2). ?
%       (Note comma --------------------------^ and no quotes -----ˆ)

:- decl static_cost_center(CostCenter) : cost_center_id

   # "Declares that @var{CostCenter} is a cost center for the cost
     analysis when performing static profiling of the declared/visible
     resources. Example:

   @begin{verbatim}
:- static_cost_center(is_prime:factorial/2).
:- static_cost_center(listsum/2).
   @end{verbatim}
". 

:- decl static_cost_center(Resource, CostCenter)
   : resource_id * cost_center_id

   # "Same as @decl{static_cost_center/1} but for resource
   @var{Resource} only.".

:- doc(cost_center_id(C), "@var{C} is the predicate id of a predicate
   that is to act as a cost center in (static) in profiling.").

:- regtype cost_center_id(C) # "@var{C} is a (static) cost center.".

cost_center_id(C) :- predname(C).

% TODO: PLG Currently, a cost center is a predicate, but this concept
% can be extended to other elements in the future, such as a program
% point, a selected piece of code, ....

:- decl load_resource_module(Module) : filename

   # "Declares a module that contains declarations and definitions to
     be loaded into @apl{ciaopp} to be able to be run during analysis
     time. This is useful for example to load the predicates that cost
     declarations such as, e.g., @decl{head_cost} or
     @decl{literal_cost} pass in their last argument.
".

