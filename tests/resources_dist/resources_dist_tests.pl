:- module(resources_dist_tests, [], [assertions, datafacts, fsyntax, hiord]).

:- doc(title, "Short regression tests for the resource analysis").
:- doc(author, "Edison Mera (original driver, tests/resources)").
:- doc(author, "Jose F. Morales").
:- doc(author, "Pedro Lopez-Garcia").

:- doc(module, "Short regression tests of @tt{analyze(resources)} that
   need only the parts of CiaoPP that are distributed: each program is
   analyzed with @tt{eterms}, @tt{shfr}, @tt{nf}, @tt{det} and
   @tt{resources}, and the output (@tt{M_co.pl}) is compared with the
   saved one (@tt{M_co.pl-good}). The analysis messages are written to
   @tt{M.stdout} and @tt{M.stderr} but not compared, since they depend
   on the installation (library caches); a test fails if the analysis
   fails or prints an error.

   The same tests can be run on the programs of another directory with
   @pred{do_dir_tests/2}, or with the executable of this module given
   that directory as argument.

   The exhaustive tests, which also use parts that are not distributed
   (@tt{nfg}, @tt{infercost}), are in @tt{tests/resources}.").

% Eager load of lazy-loadable analyzers:
:- use_module(resources(resources), []).

:- use_module(ciaopp_tests(resources/resources_tests_utils),
    [preprocess_output/2, error_msgs/1]).
:- use_module(ciaopp_tests(resources_dist/resources_dist_tests_config)).

:- use_module(library(lists), [member/2, append/3, length/2]).
:- use_module(library(io_port_reify), [io_once_port_reify/4]).
:- use_module(engine(stream_basic)).
:- use_module(engine(io_basic)).
:- use_module(library(stream_utils)).
:- use_module(library(process)).
:- use_module(library(system), [copy_file/3, delete_file/1, directory_files/2,
    working_directory/2]).
:- use_module(library(sort), [sort/2]).
:- use_module(library(pathnames), [path_concat/3]).
:- use_module(library(write), [write/1, write/2]).
:- use_module(library(read), [read/2]).

:- use_module(ciaopp(preprocess_flags), [pop_pp_flag/1, push_pp_flag/2]).
:- use_module(ciaopp(frontend_driver), [module/1, output/1]).
:- use_module(ciaopp(analyze_driver)).

% ---------------------------------------------------------------------------

:- data test_fails/0.

:- export(main/1).
% main([]): run the tests of this directory; main(Dirs): run the tests
% of each directory of Dirs (see do_dir_tests/2).
main(Dirs) :- main_(Dirs), !.
main(_) :- halt(1).

main_([]) :- !, do_tests(check).
main_(Dirs) :- all_ok(Dirs).

all_ok([]).
all_ok([Dir|Dirs]) :-
    ( do_dir_tests(Dir, check) -> Ok = yes ; Ok = no ),
    all_ok(Dirs),
    Ok = yes.

:- export(do_tests/1).
:- pred do_tests(What) # "Run every test. @var{What} can be:
   @begin{itemize}
   @item @tt{check}: analyze and compare the output with the saved one
   @item @tt{compare}: show the differences of each regressed test
   @item @tt{briefcompare}: show the status of each test
   @item @tt{save}: save the current outputs as the expected ones
   @item @tt{clean}: delete the @tt{.status} files
   @end{itemize}".

do_tests(What) :-
    init_test_data,
    ( restest_mod(M, MSpec, Opts),
      do_test_(What, M, MSpec, Opts),
        fail
    ; tests_exit(What)
    ).

:- export(do_test/2).
:- pred do_test(What, Test) # "Run @var{What} (as in @pred{do_tests/1})
   on the test @var{Test} only.".

do_test(What, M) :-
    init_test_data,
    restest_mod(M, MSpec, Opts),
    do_test_(What, M, MSpec, Opts),
    tests_exit(What).

:- export(do_dir_tests/2).
:- pred do_dir_tests(Dir, What) # "Run @var{What} (as in
   @pred{do_tests/1}) on every program of the directory @var{Dir}: each
   file @tt{Name.pl} of @var{Dir} other than an output
   (@tt{Name_co.pl}) is a test, analyzed with the default options; its
   expected output is @tt{Name_co.pl-good} in @var{Dir}.".

do_dir_tests(Dir, What) :-
    init_test_data,
    ( dir_test(Dir, M, Filename),
      run_test(What, M, Filename, []),
        fail
    ; tests_exit(What)
    ).

:- export(do_dir_test/3).
:- pred do_dir_test(Dir, What, Test) # "Run @var{What} (as in
   @pred{do_tests/1}) on the program @tt{Test.pl} of the directory
   @var{Dir} only.".

do_dir_test(Dir, What, M) :-
    init_test_data,
    atom_concat(M, '.pl', File),
    path_concat(~abs_dir(Dir), File, Filename),
    run_test(What, M, Filename, []),
    tests_exit(What).

dir_test(Dir, M, Filename) :-
    AbsDir = ~abs_dir(Dir),
    directory_files(AbsDir, Files0),
    sort(Files0, Files),
    member(File, Files),
    atom_concat(M, '.pl', File),
    \+ atom_concat(_, '_co', M),
    path_concat(AbsDir, File, Filename).

abs_dir(Dir) := AbsDir :-
    ( atom_concat('/', _, Dir) -> AbsDir = Dir
    ; working_directory(Cwd, Cwd),
      path_concat(Cwd, Dir, AbsDir)
    ).

init_test_data :-
    % Reduce verbosity to prevent false regressions.
    push_pp_flag(pplog,
                 [auto_interface, ctchecks, dump, incremental, infer, modular,
                  output,spec_module,transform_module]),
    retractall_fact(test_fails).

tests_exit(What) :-
    pop_pp_flag(pplog),
    ( What = check -> \+ current_fact(test_fails) ; true ).

do_test_(What, M, MSpec, Opts) :-
    absolute_file_name(MSpec, '_opt', '.pl', '.', Filename, _, _),
    run_test(What, M, Filename, Opts).

% ---------------------------------------------------------------------------

run_test(check, M, Filename, Opts) :- !,
    test_files(Filename, Output, _, Stdout, Stderr, StatusFile),
    io_once_port_reify(analyze_file(Filename, Output, Opts),
                       Port, OutString, ErrString),
    write_stream_output(Stdout, OutString),
    write_stream_output(Stderr, ErrString),
    ( Port = success, \+ error_msgs(ErrString) ->
        compare_output(Filename, Status, Diff),
        ( Status = 0 -> Result = pass ; Result = regressed(Diff) )
    ; Result = fail(ErrString)
    ),
    ( Result = pass -> true ; set_fact(test_fails) ),
    write_status(StatusFile, Result),
    write_result(Result, M).
run_test(save, _M, Filename, _Opts) :- !,
    test_files(Filename, Output, OutputGood, _, _, _),
    copy_file(Output, OutputGood, [overwrite]).
run_test(briefcompare, M, Filename, _Opts) :- !,
    briefmessage(~read_status(Filename), M).
run_test(compare, M, Filename, _Opts) :- !,
    Status = ~read_status(Filename),
    briefmessage(Status, M),
    ( Status = regressed ->
        compare_output(Filename, _, Diff),
        diff_log(M, Diff)
    ; Status = fail ->
        test_files(Filename, _, _, _, Stderr, _),
        error_log_header(M),
        open(Stderr, read, S),
        copy_stream(S, user_output, _), nl,
        close(S),
        error_log_tail
    ; true
    ).
run_test(clean, _M, Filename, _Opts) :- !,
    test_files(Filename, _, _, _, _, StatusFile),
    delete_file(StatusFile).
run_test(What, M, _Filename, _Opts) :-
    throw(error(unknown_test_or_action(What,M), run_test/4)).

analyze_file(Filename, OutFile, Opts) :-
    module(Filename),
    ( member(types(TypeAn), Opts) -> true ; TypeAn = eterms ),
    analyze(TypeAn),
    analyze(shfr),
    analyze(nf),
    analyze(det),
    analyze(resources),
    output(OutFile),
    normalize_vars(OutFile),
    !.

% The clauses printed in the output (e.g., of the auxiliary predicates
% that the loops package generates) show their variables as _N, with
% numbers that change from run to run. Rename them to _V1, _V2, ... in
% order of appearance, so that outputs can be compared.
normalize_vars(File) :-
    file_to_string(File, Cs0),
    norm_vars(Cs0, 0' , [], Cs),
    string_to_file(Cs, File).

norm_vars([], _, _, []).
norm_vars([0'_|Cs0], Prev, Map0, Cs) :-
    \+ id_code(Prev),
    digits(Cs0, Ds, Cs1), Ds \== [], !,
    var_number(Map0, Ds, K, Map),
    number_codes(K, KCs),
    append("_V", KCs, New),
    append(New, Cs2, Cs),
    norm_vars(Cs1, 0'0, Map, Cs2).
norm_vars([C|Cs0], _, Map, [C|Cs]) :-
    norm_vars(Cs0, C, Map, Cs).

digits([C|Cs0], [C|Ds], Cs) :- C >= 0'0, C =< 0'9, !, digits(Cs0, Ds, Cs).
digits(Cs, [], Cs).

id_code(C) :- C >= 0'a, C =< 0'z, !.
id_code(C) :- C >= 0'A, C =< 0'Z, !.
id_code(C) :- C >= 0'0, C =< 0'9, !.
id_code(0'_).

var_number(Map, Ds, K, Map) :- member(Ds-K, Map), !.
var_number(Map, Ds, K, [Ds-K|Map]) :- length(Map, N), K is N+1.

compare_output(Filename, Status, Diff) :-
    test_files(Filename, Output, OutputGood, _, _, _),
    process_call(path(diff), ['-u', OutputGood, Output],
                 [status(Status), stdout(string(Diff))]).

test_files(Path, Output, OutputGood, Stdout, Stderr, StatusFile) :-
    atom_concat(Base, '.pl', Path),
    atom_concat(Base, '_co.pl', Output),
    atom_concat(Base, '_co.pl-good', OutputGood),
    atom_concat(Base, '.stdout', Stdout),
    atom_concat(Base, '.stderr', Stderr),
    atom_concat(Base, '.status', StatusFile).

write_stream_output(File, String0) :-
    preprocess_output(String0, String),
    open(File, write, S),
    write_string(S, String),
    close(S).

write_status(StatusFile, Result) :-
    functor(Result, F, _),
    open(StatusFile, write, S),
    write(S, F), write(S, '.'),
    close(S).

read_status(Filename) := Status :-
    test_files(Filename, _, _, _, _, StatusFile),
    open(StatusFile, read, S),
    read(S, Status),
    close(S).

write_result(regressed(Diff), M) :- !,
    briefmessage(regressed, M),
    diff_log(M, Diff).
write_result(fail(ErrString), M) :- !,
    briefmessage(fail, M),
    error_log_header(M),
    write_string(ErrString), nl,
    error_log_tail.
write_result(Status, M) :-
    briefmessage(Status, M).

briefmessage(pass, M) :- !, write('PASS: '), write(M), nl.
briefmessage(fail, M) :- !, write('FAIL: '), write(M), nl.
briefmessage(regressed, M) :- !, write('REGRESSED: '), write(M), nl.
briefmessage(Status, _) :- throw(error(unknown_status(Status))).

diff_log(M, Diff) :-
    write('******************** TEST '), write(M), write(' REGRESSED ********************'), nl,
    write_string(Diff),
    write('********************'), nl.

error_log_header(M) :-
    write('******************** TEST '), write(M), write(' FAIL ********************'), nl.

error_log_tail :-
    write('********************'), nl.
