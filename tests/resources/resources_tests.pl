:- module(resources_tests, [], [assertions, datafacts, fsyntax, hiord]).

:- doc(title, "Regression tests for resource analysis.").
:- doc(author, "Edison Mera (original)").
:- doc(author, "Jose F. Morales").

% Eager load of lazy-loadable analyzers:
:- use_module(resources(resources), []).
:- use_module(infercost(infercost), []).

:- use_module(ciaopp_tests(resources/resources_tests_utils)).

:- use_module(library(hiordlib), [maplist/2, foldl/6]).
:- use_module(library(io_port_reify), [io_once_port_reify/4]).
:- use_module(library(stream_utils)).
:- use_module(library(terms)).
:- use_module(library(system)).
:- use_module(library(streams)).
:- use_module(library(write), [write/1, write/2]).
:- use_module(library(read), [read/2]).

% ---------------------------------------------------------------------------
% Modules to test

:- use_module(ciaopp_tests(resources/resources_tests_config)).

disable_test(Opts) :- member(java, Opts), !. % TODO: java tests disabled, requires 'soot'.

% ---------------------------------------------------------------------------
% TODO: merge with octesting.pl

:- use_module(library(process)).
:- use_module(library(system), [copy_file/3]).
:- use_module(library(system_extra), [del_file_nofail/1]).

% ---------------------------------------------------------------------------

:- data test_fails/0.

% TODO: runs faster in an executable due to dangling pointers in multifile predicates, FIXME!
:- export(main/0).
main :- do_tests(check), !.
main :- halt(1).

:- export(do_tests/1).
:- pred do_tests(What) # "Execute regression tests. @var{What} can be:
   @begin{itemize}
   @item @tt{check}: execute tests and compare regression results
   @item @tt{compare}: display diff log for each regressed test
   @item @tt{briefcompare}: display each test previous status
   @item @tt{save}: save current results as regression data
   @item @tt{clean}: delete `.status` files
   @end{itemize}".

do_tests(What) :-
    init_test_data,
    % Execute tests
    ( % (failure driven loop)
      restest_mod(M, MSpec, Opts), \+ disable_test(Opts),
      do_test_(What, M, MSpec, Opts),
        fail
    ; tests_exit(What)
    ).

no_test_fails(check) :- !,
    \+ current_fact(test_fails).
no_test_fails(_).

init_test_data :-
    % Fill data in
    %   ./ciaopp_cost/resources/predefres/res_exectime_hlm/auto/
    % from
    %   ./ciaopp_cost/resources/saved_results
    restore_all_profiling_results,
    % Reduce verbosity to prevent false regressions.
    push_pp_flag(pplog,
                 [auto_interface, ctchecks, dump, incremental, infer, modular,
                  output,spec_module,transform_module]),
    retractall_fact(test_fails).

tests_exit(What) :-
    pop_pp_flag(pplog),
    no_test_fails(What).

:- export(do_test/2).

:- doc(do_test(What, Test), "Runs option @var{What} on test
   @var{Test}. See @pred{do_tests/1} for valid @var{What} values.").

:- pred do_test(What, Test)
   # "Run test @var{Test}. @var{What} represents the same options as
     in @pred{do_tests}.".

do_test(What, M) :-
    init_test_data,
    restest_mod(M, MSpec, Opts),
    do_test_(What, M, MSpec, Opts),
    tests_exit(What).

do_test_(What, M, MSpec, Opts) :-
    get_test_path(MSpec, Opts, Filename),
    run_test(What, M, Filename, Opts).

% Analyze M and compare output w.r.t. regression data
run_test(check, M, Filename, Opts) :- !,
    test_output(Filename, Output, Stdout, Stderr),
    io_once_port_reify(analyze_file(Filename, Output, Opts),
                       Port,
                       OutString,
                       ErrString),
    write_stream_output(Stdout, OutString),
    write_stream_output(Stderr, ErrString),
    ( Port = success, \+ error_msgs(ErrString) ->
        ( member(expected_failure, Opts) ->
            Result = xpass
        ; % Compare
          compare_output(Filename, Status, Diff),
          ( Status = 0 ->
              Result = pass
          ; Result = regressed(Diff)
          )
        )
    ; member(expected_failure, Opts) ->
        Result = xfail
    ; Result = fail(ErrString)
    ),
    set_failure_flag(Result),
    status_output(Filename, StatusFile),
    % Output to file
    write_result(StatusFile, Result),
    % Output to stdout
    write_output(Result, M).
% Save current output as new regression data ("good output")
run_test(save, _M, Filename, _Opts) :- !,
    % Save
    save_output(Filename).
run_test(briefcompare, M, Filename, _Opts) :- !,
    briefcompare(Filename, M).
run_test(compare, M, Filename, _Opts) :- !,
    compare(Filename, M).
run_test(clean, _M, Filename, _Opts) :- !,
    delete_file(~status_output(Filename)).
run_test(What, M, _Filename, _Opts) :-
    throw(error(unknown_test_or_action(What,M), run_test/2)).

% ------------------------------------------------------------------------
%! # Check
%
% Auxiliary predicates to the `check` option.
%

set_failure_flag(pass) :- !.
set_failure_flag(xfail) :- !.
set_failure_flag(_) :-
    set_fact(test_fails).

write_stream_output(File, String0) :-
    preprocess_output(String0, String1),
    open(File, write, Stream),
    write_string(Stream, String1),
    close(Stream).

write_result(StatusFile, Result) :-
    open(StatusFile, write, Stream),
    functor(Result, F, _),
    write(Stream, F), write(Stream, '.'),
    close(Stream).

%! ## Logs
%
% Logs format.
%
% ### Error log
% ******************** TEST '<test name>' FAIL ********************
% Error: ...
% Error: ...
% ...
% ********************
error_log(M, Stderr) :-
    error_log_header(M),
    write_string(Stderr), nl,
    error_log_tail.

error_log_header(M) :-
    write('******************** TEST '), write(M), write(' FAIL ********************'), nl.

error_log_tail :-
    write('********************'), nl.

%! ### Regression log
% ******************** TEST '<test name>' REGRESSED ********************
% ... diff ...
% ********************
diff_log(M, Diff) :-
    write('******************** TEST '), write(M), write(' REGRESSED ********************'), nl,
    maplist(diff_each, Diff),
    write('********************'), nl.

% --------------------
% file:
%
% ... diff ...
% --------------------
diff_each(_File-[]) :- !.
diff_each(File-Diff) :-
    write('--------------------'), nl,
    write(File), write(':'), nl,
    nl,
    write_string(Diff),
    write('--------------------'), nl.

% ------------------------------------------------------------------------
%! ## Status files
%
% Predicates to handle status files.
%

write_output(regressed(Diff), M) :- !,
    briefmessage(regressed, M),
    diff_log(M, Diff).
write_output(fail(Stderr), M) :- !,
    briefmessage(fail, M),
    error_log(M, Stderr).
write_output(Status, M) :-
    briefmessage(Status, M).

% ------------------------------------------------------------------------
%! # Briefcompare
%
% Auxiliary predicates to the `briefcompare` option.
%

% <status>: <test name>
briefcompare(Filename, M) :-
    open(~status_output(Filename), read, Stream),
    read(Stream, Status),
    close(Stream),
    briefmessage(Status, M).

briefmessage(pass, M) :- !,
    write('PASS: '), write(M), nl.
briefmessage(fail, M) :- !,
    write('FAIL: '), write(M), nl.
briefmessage(regressed, M) :- !,
    write('REGRESSED: '), write(M), nl.
briefmessage(xfail, M) :- !,
    write('XFAIL: '), write(M), nl.
briefmessage(xpass, M) :- !,
    write('XPASS: '), write(M), nl.
briefmessage(Status, _) :-
    throw(error(unknown_status(Status))).

% ------------------------------------------------------------------------
%! # Compare
%
% Auxiliary predicates to the `compare` option.
%

compare(Filename, M) :-
    open(~status_output(Filename), read, Stream),
    read(Stream, Status),
    close(Stream),
    briefmessage(Status, M),
    comparemessage(Status, M, Filename).

comparemessage(regressed, M, Filename) :- !,
    compare_output(Filename, _, Diffs),
    diff_log(M, Diffs).
% To avoid reading the whole file to a string, we do not call error_log/2.
comparemessage(fail, M, Filename) :- !,
    error_log_header(M),
    test_output(Filename, _Output, _Stdout, ErrFile),
    open(ErrFile, read, Stream),
    copy_stream(Stream, user_output, _), nl,
    close(Stream),
    error_log_tail.
comparemessage(_, _, _).  % No need for detailed output.

% ------------------------------------------------------------------------
%! # Save
%
% Auxiliary predicates to the `save` option.
%

save_output(Filename) :-
    test_output(Filename, Output, Stdout, Stderr),
    test_output_good(Filename, OutputGood, StdoutGood, StderrGood),
    copy_file(Output, OutputGood, [overwrite]),
    copy_file(Stdout, StdoutGood, [overwrite]),
    copy_file(Stderr, StderrGood, [overwrite]).

% ------------------------------------------------------------------------

compare_output(Filename, Status, Diffs) :-
    test_output(Filename, Output, Stdout, Stderr),
    test_output_good(Filename, OutputGood, StdoutGood, StderrGood),
    foldl(compare_output_,
          [output,stdout,stderr],
          [Output,Stdout,Stderr],
          [OutputGood,StdoutGood,StderrGood],
          0-Diffs,Status-[]).

compare_output_(Name, New, Good, Status0-[Name-Diff|Diffs], Status1-Diffs) :-
    process_call(path(diff),
                 ['-u', Good, New],
                 [status(Status), stdout(string(Diff))]),
    Status1 is Status0 + Status.

get_test_path(MSpec, Opts, Filename) :-
    ( member(java, Opts) -> Ext = '.java' 
    ; Ext = '.pl'
    ),
    absolute_file_name(MSpec, '_opt', Ext, '.', Filename, _, _).

valid_extension('.pl').
valid_extension('.java').

test_output(Path, Output, Stdout, Stderr) :-
    valid_extension(Ext),
    atom_concat(PathBase, Ext, Path),
    atom_concat([PathBase, '_co', Ext], Output),
    atom_concat(PathBase, '.stdout', Stdout),
    atom_concat(PathBase, '.stderr', Stderr).

test_output_good(Path, OutputGood, StdoutGood, StderrGood) :-
    valid_extension(Ext),
    atom_concat(PathBase, Ext, Path),
    atom_concat([PathBase, '_co', Ext, '-good'], OutputGood),
    atom_concat(PathBase, '.stdout-good', StdoutGood),
    atom_concat(PathBase, '.stderr-good', StderrGood).

status_output(Path) := ~atom_concat(PathBase, '.status') :-
    valid_extension(Ext),
    atom_concat(PathBase, Ext, Path).

% ---------------------------------------------------------------------------

:- use_module(ciaopp(frontend_driver), [module/1, output/1]).
:- use_module(ciaopp(analyze_driver)).
:- use_module(ciaopp(preprocess_flags), [pop_pp_flag/1, push_pp_flag/2]).
:- use_module(ciaopp(transform_driver)).

analyze_file(Filename, OutFile, Opts) :-
    module(Filename),
    apply_analysis(Opts),
    output(OutFile),
    !.

apply_analysis(Opts) :- member(java, Opts), !,
    analyze(java_cha),
    analyze(java_nullity),
    analyze(resources).
apply_analysis(Opts) :-
    ( member(types(TypeAn), Opts) -> true
    ; TypeAn = eterms
    ),
    % TODO: 'nf' combines 'eterms' and 'shfr' (hardwired), make it more flexible
    % TODO: 'resources' requires separate types and sharing analyses, despite 'nf' does them
    analyze(TypeAn),
    analyze(shfr),
    %
    analyze(nfg), % TODO: use nf instead?
    analyze(resources),
    % TODO: deprecate, or make optional
    ( member(steps_ualb, Opts) ->
        analyze(steps_ualb)
    ; true
    ).

% (testing)
% :- redefining(analyze/1).
% analyze(A) :- display(user_error, doing_analysis(A)), nl(user_error).

