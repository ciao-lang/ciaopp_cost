:- module(res_plai_tests, [], [ciaopp_tests(ciaopp_testset), fsyntax]).


:- doc(title, "Regression tests for resource analysis with res_plai.").
:- doc(author, "Louis Rustenholz").
:- doc(author, "Edison Mera (original -- resources tests)").
:- doc(author, "Jose F. Morales (original -- resources tests)").
:- doc(author, "Remy Haemmerle (original -- ciaopp_extra test driver").
:- doc(author, "The Ciao Development Team").

:- doc(module, "This module runs the CiaoPP regression tests for
   the res_plai domain and verifies that no change in the behaviour
   of the regression tests has been detected.

   It is based on the testing framework ciaopp_tests(ciaopp_testset),
   and ciaopp_tests(ciaopp_regrtest).

   Currently, we run a single test collection (outdated, for debug).
   This test collection runs regression tests on res_plai using ciaopp_regrtest.

   It has been created on 31/01/23 to ensure the presence of (even some small)
   regression tests of res_plai in the CI, for which the output is trusted,
   verified, and up to date, while other tests are updated/fixed.
   This module is not intended to outlive the work in fixing the CI and its
   tests, and should absolutely not outlive the work in merging ciaopp's
   multiple test frameworks.

   Much of the test organisation is simply built by reusing the code in
   ciaopp_extra/tests/ciaopp_test.pl, and some of the organisation of
   ciaopp_cost/tests/resources/. Cf those modules for more information.
   Part of the code is simply copy-pasted from them.
").

% ---------------------------------------------------------------------------
% Modules to test (test collections)

:- include(ciaopp_tests(res_plai/res_plai_tests_config)).

% ---------------------------------------------------------------------------
% Interface with the ciaopp_testset package.
% Requires test/2 (provided by config), action/1, do_test/4

action(run).

:- use_module(library(process), [process_call/3]).
:- use_module(library(format), [format/2]).
:- use_module(ciaobld(config_common), [cmd_path/4]).

cmd_execname(ciaopp, R) :-
    cmd_path(ciaopp, plexe, 'ciaopp', R).

:- doc(do_test/4, "Perform an action on a set of
   tests. Currently, the only possible action is @tt{run}.").

:- pred do_test(Test, Action, _LogStream, Status)
    : (test(Test), Action == run, stream(_LogStream)) => status(Status)
 # "Runs the test collections corresponding to @var{Tests} and unifies
    @var{Status} with @tt{pass} if no change of behaviour is detected
    with respect to the saved one, or unifies @var{Status} with
    @tt{fail} otherwise".

do_test(Tests, run, _LogStream, Status) :-
    format("TEST ~w ...~n", [Tests]),
    cmd_execname(ciaopp, CiaoPPShell),
    % On success we use an error code different from 0 (i.e., 10)
    % to be sure the machine does not stop with a 0 code meaning
    % doing the test.
    ErrorCodeOnSuccess=10, ErrorCodeOnFailure=1,
    process_call(CiaoPPShell, ['-T', '-q'], % toplevel and quiet (no banner)
             [stdin(terms([
                use_module( Tests ),
                (main -> halt(ErrorCodeOnSuccess); halt(ErrorCodeOnFailure))
              ])),
              status(StatusCode)]),
    ( StatusCode = ErrorCodeOnSuccess ->
        Status = pass
    ; StatusCode = ErrorCodeOnFailure ->
        Status = fail
    ; Status = unknown(StatusCode)
    ),
    format("TEST ~w ... ~w~n", [Tests, Status]).

% ---------------------------------------------------------------------------
% Communicates test collection pass status after executing all tests
%  by failing whenever a test failure is detected.
:- pred run_tests/0 + is_det.
:- export(run_tests/0).
run_tests :-
    do_test_all(run, Pass),
    summary(run),
    Pass=pass.
