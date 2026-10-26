# CiaoPP-Cost tests

There are two sets of regression tests of the resource analysis. Each
one analyzes its programs and compares the output with the saved one
(`*_co.pl-good`).

## Short tests (`tests/resources_dist`)

Execute `ciao test ciaopp_cost` to run them. They take about a minute
and need only the parts of CiaoPP that are distributed: each program is
analyzed with `eterms`, `shfr`, `nf`, `det` and `resources`. Only the
`_co.pl` output is compared; the analysis messages (`.stdout`,
`.stderr`) are kept for inspection, and a test fails if the analysis
prints an error.

To run them, or to save new expected outputs, in the top-level:

```prolog
?- use_module(ciaopp_tests(resources_dist/resources_dist_tests)).
?- do_tests(check). % or do_test(check, Name) for one test
?- do_test(save, Name). % save the output of Name as its expected one
```

Save the output of a test only after checking it (for instance, that
its bounds hold on concrete runs).

The same driver runs the programs of any other directory: each file
`Name.pl` of the directory is a test, and its expected output is
`Name_co.pl-good` next to it.

```prolog
?- use_module(ciaopp_tests(resources_dist/resources_dist_tests)).
?- do_dir_tests('/path/to/dir', check).
?- do_dir_test('/path/to/dir', save, Name).
```

## Exhaustive tests (`tests/resources`)

The programs of `tests/resources_examples` (including
`examples/resources` through the `papers` link), analyzed with `nfg`
and, for some of them, `steps_ualb` (infercost). They need the parts
`nfgraph` and `infercost`, which are not distributed, and some of
their outputs depend on the platform. Run them with
`ciao custom_run ciaopp_cost resources_fulltests`, or in the
top-level:

```prolog
?- use_module(ciaopp_tests(resources/resources_tests)).
?- do_tests(check). % or do_test(check, Name) for one test
?- do_test(save, Name). % save the output of Name as its expected one
```
