:- module(normal_form_basic_res, [
    max_expression/1,
    min_expression/1,
    normal_form_expression/1,
    number_lattice_neginf/1,
    variable/1,
    userfunc/1
], [assertions, nativeprops, regtypes]).

:- doc(author, "Edison Mera").
:- doc(author, "Louis Rustenholz").

%! \title Normal Form Basic Resources
%
% Declares the regular types of arithmetic expressions in this
% library.
%
%! # Normal Form
%

% Examples of normal_form expression, with its translation in general form,
% to help get the intended meaning of those expressions along with the semantics.
%
% The following normal_form term corresponds to 0
%% expr([],[])
% The following normal_form term corresponds to 2
%% expr([], [factor([],2)])
% The following normal_form term corresponds to 2**$(0,1)-1
%% expr([],
%%         [
%%          factor([exp(expr([],[factor([],2)]),
%%                      expr([],[factor([$(0,1)],1)]))
%%                 ],
%%                 1
%%                ),
%%          factor([],-1)
%%         ]
%%        )
% The following normal_form term corresponds to 2*f($(0,1)-1) + 1
%% expr([term([f( expr([],[factor([$(0,1)],1),factor([],-1)]) )
%%               ],
%%               [factor([],2)]
%%              )
%%         ],
%%         [factor([],1)]
%%        )
% The following normal_form term corresponds to
% ( f(7)*$(1) )*( 2+$(2) ) + $(3)*8*4 + 2
%% expr([term([f(expr([], [factor([], 7)])),
%%             $(1)],
%%            [factor([],2),
%%             factor([$(2)], 1)])
%%       ],
%%      [factor([$(3),
%%               8
%%              ],4),
%%       factor([], 2)])

:- doc(normal_form_expression/1,
   "Normal form expressions used in this arithmetic library.
   A type, defined as follows: @includedef{normal_form_expression/1}

   Expressions are built using constructors expr, term, factor, and the items
   (variables, numerical constants, some builtins, some userfunc).
   The semantics is built alternating additive and multiplicative operators.

   Items are the basic building blocks. Factors contain items and a number.
   Terms contain items and factors. Expressions are sums of factors and terms.
   Items are multiplied with other items. Factors are summed with other factors.
   Terms are summed with other terms. Primaries are a synonym of items. Items
   may be variables, numerical constants, or user-defined/builtin functions
   called on normal form expressions.

   Intended semantics:
   - @tt{top} -> any number
   - @tt{bot} -> nothing
   - @tt{inf} -> positive infinity
   - @tt{[|expr(list_terms, list_factors)|]
         = sum([|term_i|]) + sum([|factor_i|])}

   See also @pred{normal_form_term/1}, @pred{normal_form_factor/1},
   @pred{normal_form_item/1}.").
:- prop normal_form_expression(E)
   # "E is a normal form expression, the sum of terms and factors".
normal_form_expression(top).
normal_form_expression(bot).
normal_form_expression(inf).
normal_form_expression(expr(Terms,Factors)) :-
    list(normal_form_term,Terms),
    list(normal_form_factor,Factors).

:- export(normal_form_term/1).
:- doc(normal_form_term/1,
   "A type, defined as follows: @includedef{normal_form_term/1}

   Semantics:
   @tt{[|term(list_items, list_factors)|]
       = prod([|item_i|]) * sum([|factor_i|])}").
:- prop normal_form_term(E)
   # "E is a term, the product of a product of items and a sum of factors. When
      together, i.e. in a list, terms are normally summed with each other.".
% Note that we use term/2, which is different from the standard type term/1.
% We may want to update that at some point.
normal_form_term(term(Primary, Factors)) :-
    normal_form_primary(Primary),
    list(normal_form_factor, Factors).

:- export(normal_form_factor/1).
:- doc(normal_form_factor/1,
   "A type, defined as follows: @includedef{normal_form_factor/1}

   Semantics:
   @tt{[|factor(list_items, c)|]
       = prod([|item_i|]) * c}").
:- prop normal_form_factor(E)
   # "E is a factor, the product of items and a number. When together,
      i.e. in a list, factors are normally summed with each other.".
normal_form_factor(factor(Items, C)) :-
    list(normal_form_item,Items),
    number(C).

:- export(normal_form_primary/1).
:- prop normal_form_primary/1.
% (LR) It is not clear why this synonym is needed, but we keep it temporarily as
% the name is used in several functions operating on normal form expressions.
normal_form_primary(X) :-
    list(normal_form_item,X).

:- export(normal_form_item/1).
:- doc(normal_form_item/1,
   "A type, defined as follows: @includedef{normal_form_item/1}

   Items can be
   - (General-form) variables, i.e. either @tt{$(LitNum, ArgNum)} or
     @tt{$(ArgNum)} (synonym of @tt{$(0, ArgNum)}, where a LitNum of 0 describes
     the head of the clause)
   - A builtin numerical constant (cf @lib{assertions/native_props_cost})
   - A predicate, called on arguments that are normal form expressions
     - A builtin function/expression (e.g. exp, log, sum/4, prod/4, fact/1),
       cf @file{general_form_res}
     - A user-defined function

   Semantics
   - [|var|] -> the variable var, either free or bound depending on the context
   - [|cst|] = cst (a priori as an exact real number)
   - [|f(NFE1, ... NFEm)|] = f([|NFE1|], ..., [|NFEm|]).
     Note that f may or may not be evaluated depending on the case
").
:- prop normal_form_item(E)
   # "E is a basic item of a normal form expression, i.e. a variable or a basic
      builtin or user-defined function. When together, i.e. in a list, items are
      normally multiplied with each other.".
normal_form_item(Var) :- variable(Var).
normal_form_item(Cst) :- numeric_constant(Cst).
% This representation style of functions in normal form expressions collapses a
% lot of information and prevents us from having a regtype. For future
% refactoring, we should consider adding a `fun` wrapper of the shape
% max(X,Y) -> fun(max,[X,Y]), like is done in
% res_plai's eqsolver's algebraic_function_call/1, giving
% normal_form_item(fun(N,A)) :- atom(N), list(normal_form_expression, A).
normal_form_item(Fun) :-
    Fun=..[_|Args],
    list(normal_form_expression, Args).

%! # General Form
%
% ## Terms
%

:- use_module(resources(dependency_res/position_res), [pos_t/1]).

:- regtype variable/1 #"General form variable.".

variable(V) :- indexvar(V).
variable(V) :- pos_t(V).

:- regtype number_lattice_neginf/1
   # "Set containing the real numbers, inf (top), neginf and bottom".

number_lattice_neginf(neginf).
number_lattice_neginf(X) :- number_lattice(X).

%! ## Expressions
%

:- regtype min_expression/1 # "Expression representing the minimum of two values.".
min_expression(X) :- number_lattice_neginf(X).
min_expression(min(_,_)).

:- regtype max_expression/1 # "Expression representing the maximum of two values.".
max_expression(X) :- number_lattice_neginf(X).
max_expression(max(_,_)).

:- pred userfunc(X)
   # "Tests if a term is a user-defined function.".

userfunc(X) :-
    functor(X, F, N),
    (F, N) \== ('$', 1), (F, N) \== ('$', 2),
    (F, N) \== ('+', 2), (F, N) \== ('-', 2),
    (F, N) \== ('*', 2), (F, N) \== ('/', 2),
    (F, N) \== ('-', 1), (F, N) \== (exp, 2),
    (F, N) \== (log, 2), (F, N) \== (fact, 1),
    (F, N) \== (max, 2), (F, N) \== (min, 2),
    (F, N) \== (arg, 2), (F, N) \== (arity, 1),
    (F, N) \== (head, 1), (F, N) \== (tail, 1),
    (F, N) \== (sum, 4), (F, N) \== (prod, 4).
