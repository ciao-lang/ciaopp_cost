:- bundle(ciaopp_cost).
depends([
    core,
    ciaopp-[host],
    %
    ciaomath, % eq solver
    % (Dependencies for cost and resources)
    profilercc-[optional], % (dependency from profcost, etc.)
    ciaomath, % (dependency from resources/)
    mathematica-[optional] % optional dependency from plai/domain/resources/*.
    % costmodel_wam % (dependency from resources/predefres/sta_exectime/*)
]).

alias_paths([
    ciaopp = 'src',
    domain = 'domains',
    %
    library = 'lib', % modules reachable as library(...)
    %
    infercost = 'infercost',
    %
    % resource analysis
    resources = 'resources',
    predefres = 'resources/predefres',
    profcost = 'resources/predefres/res_exectime_hlm/profiler', % TODO: move elsewhere?
    % resource analysis (under lib/) % TODO: group all under predefres?
    predefres = 'lib/resdefs/predefres',
    predefprf = 'lib/resdefs/predefprf',
    %
    ciaopp_tests = 'tests', % TODO: (find a better way)
    ciaopp_examples = 'examples' % TODO: (find a better way)
]).

lib('src').
lib('lib').
lib('resources').
% (the parts src/nfgraph, src/ctchecks, src/tr_parallel, domains/resources
% and infercost: see the bundle flags in ciaopp_cost.hooks.pl)
