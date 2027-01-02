function [fig_hand] = plot_time_history(description, time, data, varargin)

% PLOT_TIME_HISTORY  plots multiple metrics over time.
%
% Input:
%     description : (row) text to put on the plot titles [char]
%     time ...... : (1xN) time points [num or datetime]
%     data ...... : (MxN) data points, or cell array of them [num]
%     varargin .. : (char, value) pairs for other options, from:
%         Opts ......... : (class) plotting options, see Opts.m for more information
%         IgnoreEmpties  : (scalar) true/false flag to skip data that is all zeros or NaNs, default is false [bool]
%         SkipSetupPlots : (scalar) true/false flag to skip the setup_plots step, default is false [bool]
%         LogLevel ..... : (scalar) level for how much status information to display, default is 10 [num]
%         CaseName ..... : (row) name of the case, overrides Opts [char]
%         SavePlot ..... : (scalar) true/false flag to save the plot, overrides Opts [bool]
%         SavePath ..... : (row) folder to save the plot to, overrides Opts [char]
%         Classify ..... : (row) classification to put on the plot, overrides Opts [char]
%     additional arguments for make_time_plot, where many of the defaults come from Opts:
%         Name ......... : (row) name of the data, used in the legend [char]
%         Elements ..... : (1xM) names of the channels [string]
%         Units ........ : (row) units of the data [char]
%         TimeUnits .... : (row) units of the time vector, or 'datetime' for dates [char]
%         StartDate .... : (row) text to add to the X label for the date of time zero [char]
%         RmsXmin ...... : (scalar) time to start the RMS calculations [num or datetime]
%         RmsXmax ...... : (scalar) time to end the RMS calculations [num or datetime]
%         DispXmin ..... : (scalar) minimum time to display [num or datetime]
%         DispXmax ..... : (scalar) maximum time to display [num or datetime]
%         SingleLines .. : (scalar) true/false flag to plot only one channel per axes [bool]
%         FigVisible ... : (scalar) true/false flag to show the figure [bool]
%         ColorMap ..... : (row), (Nx3) or ColorMap class with the colors to use [char or num]
%         UseMean ...... : (scalar) true/false flag to use the mean instead of the RMS [bool]
%         PlotZero ..... : (scalar) true/false flag to always show zero on the Y axis [bool]
%         ShowRms ...... : (scalar) true/false flag to show the RMS in the legend [bool]
%         LegendLoc .... : (row) location of the legend, or 'none' [char]
%         SecondUnits .. : prefix, scale factor or {label, factor} for a second Y axis [char, num or cell]
%         LegendScale .. : prefix, scale factor or {label, factor} for the legend [char, num or cell]
%         YLabel ....... : (row) label for the Y axis [char]
%         YLims ........ : (1x2) limits for the Y axis [num]
%         DataAsRows ... : (scalar) true/false flag for one row (or one column) per channel [bool]
%         ExtraPlotter . : (function handle) called with the figure and axes to add more to the plot
%         UseZoh ....... : (scalar) true/false flag to plot with a zero-order hold [bool]
%         LabelVertLines : (scalar) true/false flag to label the RMS start and stop lines in the legend [bool]
%         UseDatashader  : (scalar) true/false flag for datashader, which is not yet implemented [bool]
%         FigAx ........ : (1xN) cell array of {figure, axes} pairs to plot on
%         PlotType ..... : (row) type of plot, from {'time', 'scatter'} [char]
%
% Output:
%     fig_hand : (scalar) figure handle
%
% Prototype:
%     description = 'Random Data';
%     time        = 1:10;
%     data        = rand(5, length(time));
%     fig_hand    = matspace.plotting.plot_time_history(description, time, data);
%
%     % clean up
%     close(fig_hand);
%
% See Also:
%     matspace.plotting.make_time_plot, matspace.plotting.setup_plots
%
% Change Log:
%     1.  Written by David C. Stauffer in September 2017.
%     2.  Updated by David C. Stauffer in March 2019 to be a wrapper to an even more generic
%         function for plotting.
%     3.  Updated by David C. Stauffer in April 2020 to put into a package.
%     4.  Rewritten by David C. Stauffer in January 2026 based on newer python version.
%     5.  Updated in December 2026 to correctly use all the options that override the ones in Opts.
%     6.  Updated by David C. Stauffer in January 2027 to convert the options to match the form of the time.

%% Imports
import matspace.plotting.get_start_date
import matspace.plotting.ignore_plot_data
import matspace.plotting.make_time_plot
import matspace.plotting.Opts
import matspace.plotting.private.fun_is_bool
import matspace.plotting.private.fun_is_data
import matspace.plotting.private.fun_is_log_level
import matspace.plotting.private.fun_is_opts
import matspace.plotting.private.fun_is_text
import matspace.plotting.private.fun_is_time
import matspace.plotting.private.kwargs_pop
import matspace.plotting.setup_plots

%% Parser
% Argument parser
p = inputParser;
p.KeepUnmatched = true;
addRequired(p, 'Description', @fun_is_text);
addRequired(p, 'Time', @fun_is_time);
addRequired(p, 'Data', @fun_is_data);
addParameter(p, 'Opts', Opts(), @fun_is_opts);
addParameter(p, 'IgnoreEmpties', false, @fun_is_bool);
addParameter(p, 'SkipSetupPlots', false, @fun_is_bool);
addParameter(p, 'LogLevel', 10, @fun_is_log_level);
% do parse
parse(p, description, time, data, varargin{:});
% create some convenient aliases
opts             = p.Results.Opts;
ignore_empties   = p.Results.IgnoreEmpties;
skip_setup_plots = p.Results.SkipSetupPlots;
log_level        = p.Results.LogLevel;
unmatched        = p.Unmatched;

%% Check for valid data
if ignore_plot_data(data, ignore_empties)
    if log_level >= 5
        fprintf(1, ' %s plot skipped due to missing data.\n', description);
    end
    fig_hand = gobjects(1, 0);  % TODO: handle FigAx input case
    return
end

%% Processing
% make local copy of opts that can be modified without changing the original
this_opts = Opts(opts);
% allow opts to convert as necessary
if iscell(time)
    is_date = any(cellfun(@isdatetime, time));
else
    is_date = isdatetime(time);
end
if is_date
    this_opts = this_opts.convert_dates('datetime');
elseif strcmp(opts.time_unit, 'datetime')
    this_opts = this_opts.convert_dates('sec');
end
% opts overrides
[this_opts.case_name, unmatched] = kwargs_pop(unmatched, 'CaseName', this_opts.case_name);
[this_opts.save_plot, unmatched] = kwargs_pop(unmatched, 'SavePlot', this_opts.save_plot);
[this_opts.save_path, unmatched] = kwargs_pop(unmatched, 'SavePath', this_opts.save_path);
[this_opts.classify,  unmatched] = kwargs_pop(unmatched, 'Classify', this_opts.classify);

% alias opts
[time_units,   unmatched] = kwargs_pop(unmatched, 'TimeUnits', this_opts.time_base);
[start_date,   unmatched] = kwargs_pop(unmatched, 'StartDate', this_opts.get_date_zero_str());
[rms_xmin,     unmatched] = kwargs_pop(unmatched, 'RmsXmin', this_opts.rms_xmin);
[rms_xmax,     unmatched] = kwargs_pop(unmatched, 'RmsXmax', this_opts.rms_xmax);
[disp_xmin,    unmatched] = kwargs_pop(unmatched, 'DispXmin', this_opts.disp_xmin);
[disp_xmax,    unmatched] = kwargs_pop(unmatched, 'DispXmax', this_opts.disp_xmax);
[single_lines, unmatched] = kwargs_pop(unmatched, 'SingleLines', this_opts.sing_line);
[color_map,    unmatched] = kwargs_pop(unmatched, 'ColorMap', this_opts.colormap);
if isempty(color_map)
    color_map = parula(8);  % TODO: make full ColorMap class
end
[use_mean,     unmatched] = kwargs_pop(unmatched, 'UseMean', this_opts.use_mean);
[lab_vert,     unmatched] = kwargs_pop(unmatched, 'LabelVertLines', this_opts.lab_vert);
[plot_zero,    unmatched] = kwargs_pop(unmatched, 'PlotZero', this_opts.show_zero);
[show_rms,     unmatched] = kwargs_pop(unmatched, 'ShowRms', this_opts.show_rms);
[legend_loc,   unmatched] = kwargs_pop(unmatched, 'LegendLoc', this_opts.leg_spot);
[fig_visible,  unmatched] = kwargs_pop(unmatched, 'FigVisible', this_opts.show_plot);

%% Plot data
% call wrapper function for most of the details
unmatched_args = namedargs2cell(unmatched);
fig_hand = make_time_plot(...
    description, ...
    time, ...
    data, ...
    unmatched_args{:}, ...
    TimeUnits=time_units, ...
    StartDate=start_date, ...
    RmsXmin=rms_xmin, ...
    RmsXmax=rms_xmax, ...
    DispXmin=disp_xmin, ...
    DispXmax=disp_xmax, ...
    SingleLines=single_lines, ...
    ColorMap=color_map, ...
    UseMean=use_mean, ...
    LabelVertLines=lab_vert, ...
    PlotZero=plot_zero, ...
    ShowRms=show_rms, ...
    LegendLoc=legend_loc, ...
    FigVisible=fig_visible);

if ~skip_setup_plots
    setup_plots(fig_hand, this_opts);
end