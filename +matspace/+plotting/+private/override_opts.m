function [opts] = override_opts(opts, kwargs)

% OVERRIDE_OPTS  overrides the plotting options with any that were explicitly given to the plotting function.
%
% Summary:
%     Opts is a value class, so this doesn't change the original one.
%
% Input:
%     opts . : (class) plotting options, see Opts.m for more information
%     kwargs : (struct) given arguments, which may include CaseName, SavePlot, SavePath and Classify
%
% Output:
%     opts : (class) updated plotting options
%
% Prototype:
%     opts = matspace.plotting.Opts();
%     new_opts = matspace.plotting.private.override_opts(opts, struct(CaseName='New'));
%     assert(strcmp(new_opts.case_name, 'New'));
%     assert(isempty(opts.case_name));
%
% See Also:
%     matspace.plotting.Opts
%
% Change Log:
%     1.  Written in December 2026.

arguments
    opts (1, 1) matspace.plotting.Opts
    kwargs (1, 1) struct
end

if isfield(kwargs, 'CaseName')
    opts.case_name = kwargs.CaseName;
end
if isfield(kwargs, 'SavePlot')
    opts.save_plot = kwargs.SavePlot;
end
if isfield(kwargs, 'SavePath')
    opts.save_path = kwargs.SavePath;
end
if isfield(kwargs, 'Classify')
    opts.classify = kwargs.Classify;
end