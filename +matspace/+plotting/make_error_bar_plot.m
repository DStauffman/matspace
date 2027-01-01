function [fig_hand] = make_error_bar_plot(description, time, data, mins, maxs, varargin)

% MAKE_ERROR_BAR_PLOT  plots data versus time with error bars.
%
% Input:
%     description : (row) text to put on the plot titles [char]
%     time ...... : (1xN) time points [num or datetime]
%     data ...... : (MxN) data points, or cell array of them [num]
%     mins ...... : (MxN) lower bounds of the data [num]
%     maxs ...... : (MxN) upper bounds of the data [num]
%     varargin .. : (char, value) pairs for other options, from:
%         Name ......... : (row) name of the data, used in the legend [char]
%         Elements ..... : (1xM) names of the channels, default is "Channel 1", etc. [string]
%         Units ........ : (row) units of the data [char]
%         TimeUnits .... : (row) units of the time vector, or 'datetime' for dates, default is 'sec' [char]
%         StartDate .... : (row) text to add to the X label for the date of time zero [char]
%         RmsXmin ...... : (scalar) time to start the RMS calculations, default is -inf [num or datetime]
%         RmsXmax ...... : (scalar) time to end the RMS calculations, default is inf [num or datetime]
%         DispXmin ..... : (scalar) minimum time to display, default is -inf [num or datetime]
%         DispXmax ..... : (scalar) maximum time to display, default is inf [num or datetime]
%         SingleLines .. : (scalar) true/false flag to plot only one channel per axes [bool]
%         FigVisible ... : (scalar) true/false flag to show the figure, default is true [bool]
%         ColorMap ..... : (row), (Nx3) or ColorMap class with the colors to use [char or num]
%         UseMean ...... : (scalar) true/false flag to use the mean instead of the RMS, default is false [bool]
%         PlotZero ..... : (scalar) true/false flag to always show zero on the Y axis, default is false [bool]
%         ShowRms ...... : (scalar) true/false flag to show the RMS in the legend, default is true [bool]
%         IgnoreEmpties  : (scalar) true/false flag to skip data that is all zeros or NaNs, default is false [bool]
%         LegendLoc .... : (row) location of the legend, or 'none', default is 'Best' [char]
%         SecondUnits .. : prefix, scale factor or {label, factor} for a second Y axis [char, num or cell]
%         LegendScale .. : prefix, scale factor or {label, factor} for the legend, default is 'unity' [char, num or cell]
%         YLabel ....... : (row) label for the Y axis, default is built from the description and units [char]
%         YLims ........ : (1x2) limits for the Y axis, default is automatic [num]
%         DataAsRows ... : (scalar) true/false flag for one row (or one column) per channel, default is true [bool]
%         ExtraPlotter . : (function handle) called with the figure and axes to add more to the plot
%         UseZoh ....... : (scalar) true/false flag to plot with a zero-order hold, default is false [bool]
%         LabelVertLines : (scalar) true/false flag to label the RMS start and stop lines in the legend [bool]
%         FigAx ........ : (1xN) cell array of {figure, axes} pairs to plot on, default is to create them
%
% Output:
%     fig_hand : (scalar) figure handle
%
% Prototype:
%     description      = 'Random Data Error Bars';
%     time             = 0:10;
%     data             = [3.0; -2.0; 5.0] + rand(3, 11);
%     mins             = data - 0.5 * rand(3, 11);
%     maxs             = data + 1.5 * rand(3, 11);
%     name             = '';
%     elements         = ["x", "y", "z"];
%     units            = 'rad';
%     time_units       = 'sec';
%     start_date       = [', t0 = ',char(datetime('now'))];
%     rms_xmin         = 1;
%     rms_xmax         = 10;
%     disp_xmin        = -2;
%     disp_xmax        = inf;
%     single_lines     = false;
%     color_map        = matspace.plotting.colors.tab10();
%     use_mean         = false;
%     plot_zero        = false;
%     show_rms         = true;
%     legend_loc       = 'best';
%     second_units     = 'milli';
%     legend_scale     = '';
%     y_label          = '';
%     data_as_rows     = true;
%     extra_plotter    = [];
%     use_zoh          = false;
%     label_vert_lines = true;
%     fig_ax           = [];
%     fig_hand  = matspace.plotting.make_error_bar_plot(description, time, data, mins, maxs, Name=name, ...
%         Elements=elements, Units=units, TimeUnits=time_units, StartDate=start_date, ...
%         RmsXmin=rms_xmin, RmsXmax=rms_xmax, DispXmin=disp_xmin, DispXmax=disp_xmax, ...
%         SingleLines=single_lines, ColorMap=color_map, UseMean=use_mean, PlotZero=plot_zero, ...
%         ShowRms=show_rms, LegendLoc=legend_loc, SecondUnits=second_units, ...
%         LegendScale=legend_scale, YLabel=y_label, DataAsRows=data_as_rows, ...
%         ExtraPlotter=extra_plotter, UseZoh=use_zoh, LabelVertLines=label_vert_lines, ...
%         FigAx=fig_ax);
%
%     % Close plots
%     close(fig_hand);
%
% Change Log:
%     1.  Written by David C. Stauffer in MATLAB in October 2011, updated in 2018.
%     2.  Ported to Python by David C. Stauffer in March 2019.
%     3.  Made fully functional by David C. Stauffer in April 2020.
%     4.  Wrapped to the generic do everything version by David C. Stauffer in March 2021
%     5.  Ported to Matlab by David C. Stauffer in January 2026.
%     6.  Updated in December 2026 to use the ignore empties option and correct plotting single lines.

%% Imports
import matspace.plotting.colors.ColorMap
import matspace.plotting.ignore_plot_data
import matspace.plotting.plot_second_units_wrapper
import matspace.plotting.private.build_indices
import matspace.plotting.private.calc_rms
import matspace.plotting.private.create_figure
import matspace.plotting.private.fun_is_2nd_units
import matspace.plotting.private.fun_is_bool
import matspace.plotting.private.fun_is_bound
import matspace.plotting.private.fun_is_colormap
import matspace.plotting.private.fun_is_data
import matspace.plotting.private.fun_is_extra_plotter
import matspace.plotting.private.fun_is_fig_ax
import matspace.plotting.private.fun_is_lim
import matspace.plotting.private.fun_is_text
import matspace.plotting.private.fun_is_time
import matspace.plotting.private.get_units
import matspace.plotting.private.get_ylabels
import matspace.plotting.private.label_x
import matspace.plotting.private.make_time_and_data_lists
import matspace.plotting.private.plot_linear
import matspace.plotting.private.plot_zoh
import matspace.plotting.plot_vert_lines
import matspace.plotting.show_zero_ylim
import matspace.plotting.zoom_ylim
import matspace.utils.ifelse

%% Parser
% Argument parser
p = inputParser;
addRequired(p, 'Description', @fun_is_text);
addRequired(p, 'Time', @fun_is_time);
addRequired(p, 'Data', @fun_is_data);
addRequired(p, 'Mins', @fun_is_data);
addRequired(p, 'Maxs', @fun_is_data);
addParameter(p, 'Name', '', @fun_is_text);
addParameter(p, 'Elements', strings(0), @isstring);
addParameter(p, 'Units', '', @fun_is_text);
addParameter(p, 'TimeUnits', 'sec', @fun_is_text);
addParameter(p, 'StartDate', '', @fun_is_text);
addParameter(p, 'RmsXmin', -inf, @fun_is_bound);
addParameter(p, 'RmsXmax', inf, @fun_is_bound);
addParameter(p, 'DispXmin', -inf, @fun_is_bound);
addParameter(p, 'DispXmax', inf, @fun_is_bound);
addParameter(p, 'SingleLines', false, @fun_is_bool)
addParameter(p, 'FigVisible', true, @fun_is_bool);
addParameter(p, 'ColorMap', [], @fun_is_colormap);
addParameter(p, 'UseMean', false, @fun_is_bool);
addParameter(p, 'PlotZero', false, @fun_is_bool);
addParameter(p, 'ShowRms', true, @fun_is_bool);
addParameter(p, 'IgnoreEmpties', false, @fun_is_bool);
addParameter(p, 'LegendLoc', 'Best', @fun_is_text);
addParameter(p, 'SecondUnits', nan, @fun_is_2nd_units);
addParameter(p, 'LegendScale', 'unity', @fun_is_2nd_units);
addParameter(p, 'YLabel', '', @fun_is_text);
addParameter(p, 'YLims', [], @fun_is_lim);
addParameter(p, 'DataAsRows', true, @fun_is_bool);
addParameter(p, 'ExtraPlotter', [], @fun_is_extra_plotter);
addParameter(p, 'UseZoh', false, @fun_is_bool);
addParameter(p, 'LabelVertLines', false, @fun_is_bool);
addParameter(p, 'FigAx', [], @fun_is_fig_ax);
% do parse
parse(p, description, time, data, mins, maxs, varargin{:});
% create some convenient aliases
name             = p.Results.Name;
elements         = p.Results.Elements;
units            = p.Results.Units;
time_units       = p.Results.TimeUnits;
start_date       = p.Results.StartDate;
rms_xmin         = p.Results.RmsXmin;
rms_xmax         = p.Results.RmsXmax;
disp_xmin        = p.Results.DispXmin;
disp_xmax        = p.Results.DispXmax;
single_lines     = p.Results.SingleLines;
color_map        = p.Results.ColorMap;
use_mean         = p.Results.UseMean;
plot_zero        = p.Results.PlotZero;
show_rms         = p.Results.ShowRms;
ignore_empties   = p.Results.IgnoreEmpties;
legend_loc       = p.Results.LegendLoc;
second_units     = p.Results.SecondUnits;
legend_scale     = p.Results.LegendScale;
y_label          = p.Results.YLabel;
ylims            = p.Results.YLims;
data_as_rows     = p.Results.DataAsRows;
extra_plotter    = p.Results.ExtraPlotter;
use_zoh          = p.Results.UseZoh;
label_vert_lines = p.Results.LabelVertLines;
fig_ax           = p.Results.FigAx;
fig_visible      = ifelse(p.Results.FigVisible, 'on', 'off');

% hard-coded values
return_err = nargout > 1;  % TODO: remove this restriction
leg_format = '%1.3f';

% build lists of time and data
[times, datum] = make_time_and_data_lists(time, data, DataAsRows=data_as_rows);
num_channels = length(times);
time_is_date = ~isempty(times) && isdatetime(times{1});

% check for valid data
is_ignored = cellfun(@(x) ignore_plot_data(x, ignore_empties), datum);
if ignore_empties && all(is_ignored)
    fig_hand = gobjects(1, 0);
    return
end

% optional inputs
if isempty(elements)
    elements = "Channel " + arrayfun(@string, 1:num_channels);
end
if length(elements) ~= num_channels
    error('matspace:plotting:SizeMismatch', 'The given elements need to match the data sizes, got %i and %i.', num_channels, length(elements));
end

% build RMS indices
if show_rms || return_err
    ix = build_indices(times, rms_xmin, rms_xmax);
end

% create a colormap
cm = ColorMap(color_map);

% calculate the rms (or mean) values
if show_rms || return_err
    [data_func, func_name] = calc_rms(datum, ix.one, UseMean=use_mean);
end

% unit conversion value
[new_units, unit_conv, leg_units, leg_conv] = get_units(units, second_units, legend_scale);

% plotting options
if use_zoh
    plot_func = @plot_zoh;
else
    plot_func = @plot_linear;
end

% extra errorbar calculations
err_neg = cell(size(datum));
if isvector(mins)
    err_neg(:) = cellfun(@(x) x - mins, datum, UniformOutput=false);
elseif data_as_rows
    for i = 1:numel(datum)
        err_neg{i} = datum{i} - mins(i, :);
    end
else
    for i = 1:numel(datum)
        err_neg{i} = datum{i} - mins(:, i);
    end
end
err_pos = cell(size(datum));
if isvector(maxs)
    err_pos(:) = cellfun(@(x) maxs - x, datum, UniformOutput=false);
elseif data_as_rows
    for i = 1:numel(datum)
        err_pos{i} = maxs(i, :) - datum{i};
    end
else
    for i = 1:numel(datum)
        err_pos{i} = maxs(:, i) - datum{i};
    end
end

% build labels
y_labels = get_ylabels(num_channels, y_label, Elements=elements, SingleLines=single_lines, Description=description, Units=units);

if isempty(fig_ax)
    % get the number of figures and axes to make
    num_figs = 1;
    num_rows = ifelse(single_lines, num_channels, 1);
    num_cols = 1;
    fig_ax = create_figure(num_figs, num_rows, num_cols, Description=description, Visible=fig_visible);
    if ~single_lines
        fig_ax = repmat(fig_ax, [1 num_channels]);
    end
end
if length(fig_ax) ~= num_channels
    error('matspace:plotting:SizeMismatch', 'Expecting a (figure, axes) pair for each channel in data.');
end
fig_hand = fig_ax{1}{1};
if single_lines
    ax = cellfun(@(x) x{2}, fig_ax);
else
    ax = fig_ax{1}{2};
end

for i = 1:num_channels
    this_axes = fig_ax{i}{2};
    this_time = times{i};
    this_data = datum{i};
    this_err_neg = err_neg{i};
    this_err_pos = err_pos{i};
    this_ylabel  = y_labels{i};
    if ~isempty(name)
        this_label = [char(name),' ',elements{i}];
    else
        this_label = elements{i};
    end
    if show_rms
        value = num2str(leg_conv * data_func{i}, leg_format);
        if ~isempty(leg_units)
            this_label = [this_label, ' (',func_name,': ',value,' ',leg_units,')'];  %#ok<AGROW>
        else
            this_label = [this_label, ' (',func_name,': ',value,')'];  %#ok<AGROW>
        end
    end
    if ~is_ignored(i)
        this_color = cm.get_color(i);
        plot_func(...
            this_axes, ...
            this_time, ...
            this_data, ...
            Marker='.', ...
            MarkerSize=4, ...
            MarkerFacecolor='none', ...
            LineStyle='-', ...
            DisplayName=this_label, ...
            Color=this_color);  % zorder=3
        % plot error bars
        errorbar(this_axes, ...
            this_time, ...
            this_data, ...
            this_err_neg, ...
            this_err_pos, ...
            Color=this_color, ...
            Marker='none', ...
            LineStyle='none', ...
            CapSize=2, ...
            DisplayName='', ...
            HandleVisibility='off');  % zorder=5
    end
    x_lim = label_x(this_axes, disp_xmin, disp_xmax, time_is_date, time_units, start_date);
    if ~is_ignored(i)
        zoom_ylim(this_axes, [], [], TStart=x_lim(1), TFinal=x_lim(2));
    end
    if plot_zero
        show_zero_ylim(this_axes)
    end
    if ~isempty(ylims)
        ylim(this_axes, ylims);
    end
    if i == 1
        title(this_axes, description);
    end
    if ~isempty(this_ylabel)
        ylabel(this_axes, this_ylabel);
        grid(this_axes, 'on');
        % optionally add second Y axis
        plot_second_units_wrapper(this_axes, {new_units, unit_conv});
        % plot RMS lines
        if show_rms
            vert_labels = ifelse(~use_mean, strings(1, 0), ["Mean Start Time", "Mean Stop Time"]);
            plot_vert_lines(this_axes, ix.pts, ShowInLegend=label_vert_lines, Labels=vert_labels);
        end
    end
end

if single_lines
    sgtitle(fig_hand, description);
end

% plot any extra information through a generic callable
if ~isempty(extra_plotter)
    extra_plotter(fig_hand, ax);
end

% add legend at the very end once everything has been done
if ~strcmpi(legend_loc, 'none')
    for i = 1:length(ax)
        this_axes = ax(i);
        legend(this_axes, 'show', 'Location', legend_loc);
    end
end