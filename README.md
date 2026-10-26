# Cost analysis component of CiaoPP

The cost analysis component of CiaoPP provides an implementation of
the **parametric cost analysis approach** that can be instantiated to
infer a wide range of resources, notions of cost, and approximations,
for different programming languages and execution models.

- It infers both **upper and lower bounds** on the cost of programs and
procedures given as **functions that depend on data sizes** and possibly
other parameters. Such functions can be polynomial, exponential,
summation, and logarithmic, as well as multivariate functions.
Besides concrete functions, it can also infer asymptotic complexity
orders. It can also output the cost expressions as recurrence
equations or as recursive programs, if so desired or if a closed form
cannot be found. 

- It operates on a Horn clause-based intermediate representation, as a
way to **support different input languages**, by a translation of the
input programs to such representation.

- In order to instantiate the general framework, the user can provide
assertions to **define the resources** of interest, including compound
resources, and the consumption that basic elements of the input
language (e.g., commands, instructions, bytecodes, built-ins, etc.)
make of such resources. This constitutes the **cost model.**

- It also infers data **size relations (functions)** and sized types,
using different size metrics, derived automatically, e.g.: list
length, data structure depth or size, actual value of a number, number
of steps of the application of a type definition, etc.

This component implements the
[CiaoPP](https://github.com/ciao-lang/ciaopp) general cost analysis
framework and several instantiations that infer a good number of
resources.  Other features of the full cost analysis are distributed
as separate bundles.
See the [CiaoPP documentation](https://ciao-lang.org/ciao/build/doc/ciaopp.html/) 
for details.

CiaoPP is distributed under the GNU general public license.

## Notes on usage

Use these commands to calibrate or save the current calibration for 
CiaoPP high-level cost model:
```
$ ciao custom_run ciaopp_cost calibrateciaopp
$ ciao custom_run ciaopp_cost save_calibrateciaopp
```
