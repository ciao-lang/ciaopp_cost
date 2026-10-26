:- package(res_exectime_hlm).

%:- include(predefres(res_exectime_hlm/res_exectime_hlm_indep_auto)).
%:- include(predefres(res_exectime_hlm/res_exectime_hlm_dep_auto)).

:- include(predefres(res_exectime_hlm/auto/res_exectime_hlm_indep)).
:- include(predefres(res_exectime_hlm/auto/res_exectime_hlm_dep)).


:- doc(bug, "This package causes a Memory allocation failure (due
    to it uses too many resources -- EMM.").
