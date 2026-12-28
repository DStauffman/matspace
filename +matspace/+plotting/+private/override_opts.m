function [opts] = override_opts(opts, kwargs)

% Overrides the plotting options with any that were explicitly given to the plotting function.
%
% Note that Opts is a value class, so this doesn't change the original one.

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