function [fig_hand] = make_bar_plot(description, time, data, varargin)

% MAKE_BAR_PLOT  plots a filled bar chart, using methods optimized for larger data sets.
%
% Input:
%     description : (row) text to put on the plot titles [char]
%     time ...... : (1xN) time points [num or datetime]
%     data ...... : (MxN) data points, or cell array of them [num]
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
%         FigVisible ... : (scalar) true/false flag to show the figure, default is true [bool]
%         ColorMap ..... : (row), (Nx3) or ColorMap class with the colors to use [char or num]
%         UseMean ...... : (scalar) true/false flag to use the mean instead of the RMS, default is false [bool]
%         PlotZero ..... : (scalar) true/false flag to always show zero on the Y axis, default is false [bool]
%         ShowRms ...... : (scalar) true/false flag to show the RMS in the legend, default is true [bool]
%         IgnoreEmpties  : (scalar) true/false flag to skip data that is all zeros or NaNs, default is false [bool]
%         LegendLoc .... : (row) location of the legend, or 'none', default is 'Best' [char]
%         SecondUnits .. : prefix, scale factor or {label, factor} for a second Y axis [char, num or cell]
%         LegendScale .. : prefix, scale factor or {label, factor} for the legend, default is {'%', 1} [char, num or cell]
%         YLabel ....... : (row) label for the Y axis, default is built from the description and units [char]
%         YLims ........ : (1x2) limits for the Y axis, default is automatic [num]
%         DataAsRows ... : (scalar) true/false flag for one row (or one column) per channel, default is true [bool]
%         ExtraPlotter . : (function handle) called with the figure and axes to add more to the plot
%         LabelVertLines : (scalar) true/false flag to label the RMS start and stop lines in the legend [bool]
%         FigAx ........ : (1xN) cell array of {figure, axes} pairs to plot on, default is to create them
%
% Output:
%     fig_hand : (scalar) figure handle
%
% Prototype:
%     description      = 'Test vs Time';
%     time             = 2000:1/12:2005;
%     data             = rand(5, length(time));
%     mag              = sum(data, 1);
%     data             = 100 * data ./ mag;
%     name             = '';
%     elements         = strings(1, 0);
%     units            = '%';
%     time_units       = 'sec';
%     start_date       = '';
%     rms_xmin         = -inf;
%     rms_xmax         = inf;
%     disp_xmin        = -inf;
%     disp_xmax        = inf;
%     color_map        = matspace.plotting.colors.paired();
%     use_mean         = true;
%     plot_zero        = false;
%     show_rms         = true;
%     ignore_empties   = false;
%     legend_loc       = 'best';
%     second_units     = '';
%     y_label          = '';
%     data_as_rows     = true;
%     extra_plotter    = [];
%     label_vert_lines = true;
%     fig_ax           = [];
%     fig_hand = matspace.plotting.make_bar_plot(description, time, data, Name=name, Elements=elements, ...
%         Units=units, TimeUnits=time_units, StartDate=start_date, RmsXmin=rms_xmin, RmsXmax=rms_xmax, ...
%         DispXmin=disp_xmin, DispXmax=disp_xmax, ColorMap=color_map, UseMean=use_mean, ...
%         PlotZero=plot_zero, ShowRms=show_rms, IgnoreEmpties=ignore_empties, ...
%         LegendLoc=legend_loc, SecondUnits=second_units, YLabel=y_label, DataAsRows=data_as_rows, ...
%         ExtraPlotter=extra_plotter, LabelVertLines=label_vert_lines, FigAx=fig_ax);
%
%     % Close plots
%     close(fig_hand);
%
% Change Log:
%     1.  Written by David C. Stauffer in March 2021.
%     2.  Translated in Matlab by David C. Stauffer in January 2026.
%     3.  Updated in December 2026 to use the legend scale option.
%     4.  Updated by David C. Stauffer in December 2026 to draw the bars at the correct times for dates.
%     5.  Updated by David C. Stauffer in December 2026 to use the FigAx option, and to match the legend to the bars.
%     6.  Updated by David C. Stauffer in January 2027 to check that all the channels have the same times.

%% Imports
import matspace.plotting.colors.ColorMap
import matspace.plotting.ignore_plot_data
import matspace.plotting.plot_second_units_wrapper
import matspace.plotting.plot_vert_lines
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
import matspace.plotting.show_zero_ylim
import matspace.utils.ifelse

%% Parser
% Argument parser
p = inputParser;
addRequired(p, 'Description', @fun_is_text);
addRequired(p, 'Time', @fun_is_time);
addRequired(p, 'Data', @fun_is_data);
addParameter(p, 'Name', '', @fun_is_text);
addParameter(p, 'Elements', strings(0), @isstring);
addParameter(p, 'Units', '', @fun_is_text);
addParameter(p, 'TimeUnits', 'sec', @fun_is_text);
addParameter(p, 'StartDate', '', @fun_is_text);
addParameter(p, 'RmsXmin', -inf, @fun_is_bound);
addParameter(p, 'RmsXmax', inf, @fun_is_bound);
addParameter(p, 'DispXmin', -inf, @fun_is_bound);
addParameter(p, 'DispXmax', inf, @fun_is_bound);
addParameter(p, 'FigVisible', true, @fun_is_bool);
addParameter(p, 'ColorMap', [], @fun_is_colormap);
addParameter(p, 'UseMean', false, @fun_is_bool);
addParameter(p, 'PlotZero', false, @fun_is_bool);
addParameter(p, 'ShowRms', true, @fun_is_bool);
addParameter(p, 'IgnoreEmpties', false, @fun_is_bool);
addParameter(p, 'LegendLoc', 'Best', @fun_is_text);
addParameter(p, 'SecondUnits', nan, @fun_is_2nd_units);
addParameter(p, 'LegendScale', {'%', 1.0}, @fun_is_2nd_units);
addParameter(p, 'YLabel', '', @fun_is_text);
addParameter(p, 'YLims', [], @fun_is_lim);
addParameter(p, 'DataAsRows', true, @fun_is_bool);
addParameter(p, 'ExtraPlotter', [], @fun_is_extra_plotter);
addParameter(p, 'LabelVertLines', false, @fun_is_bool);
addParameter(p, 'FigAx', [], @fun_is_fig_ax);
% do parse
parse(p, description, time, data, varargin{:});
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
label_vert_lines = p.Results.LabelVertLines;
fig_ax           = p.Results.FigAx;
fig_visible      = ifelse(p.Results.FigVisible, 'on', 'off');

% hard-coded values
return_err = nargout > 1;  % TODO: remove this restriction
leg_format = '%1.3f';

% check for valid data
if ignore_plot_data(data, ignore_empties)
    error('matspace:plotting:NoData', 'You must have some data to plot.');
elseif isempty(data)
    fig_hand = gobjects(1, 0);
    return
end

% build lists of time and data
[times, datum] = make_time_and_data_lists(time, data, DataAsRows=data_as_rows);
num_channels = length(times);
time_is_date = ~isempty(times) && isdatetime(times{1});

% optional inputs
if isempty(elements)
    elements = "Channel " + arrayfun(@string, 1:num_channels);
end
if length(elements) ~= num_channels
    error('matspace:plotting:SizeMismatch', 'The given elements need to match the data sizes, got %i and %i.', num_channels, length(elements));
end

% the channels are stacked on each other, so they must have the same times
if ~all(cellfun(@(x) isequaln(x(:), times{1}(:)), times))
    error('matspace:plotting:SizeMismatch', 'Every channel must use the same time vector to be able to stack them.');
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

% extra bar calculations
last = zeros(size(datum{1}));
bottoms = cell(1, length(datum) + 1);
bottoms{1} = last;
for i = 1:length(datum)
    new = datum{i};
    new(isnan(new)) = 0;
    last = last + new;
    bottoms{i + 1} = last;
end

% build labels
y_labels_r = get_ylabels(num_channels, y_label, Elements=elements, SingleLines=false, Description=description, Units=units);
y_labels = y_labels_r(end:-1:1);

if isempty(fig_ax) || isempty(fig_ax{1})
    fig_ax = create_figure(1, 1, 1, Description=description, Visible=fig_visible);
end
fig_hand = fig_ax{1}{1};
ax = fig_ax{1}{2};
hold(ax, 'on');

for i = num_channels:-1:1
    this_ylabel = y_labels{i};
    this_label = elements{i};
    if ~isempty(this_label)
        this_label = [char(name),' ',this_label];  %#ok<AGROW>
    end
    if show_rms
        value = num2str(leg_conv * data_func{i}, leg_format);
        if ~isempty(leg_units)
            this_label = [this_label,' (',func_name,': ',value,' ',leg_units,')'];  %#ok<AGROW>
        else
            this_label = [this_label,' (',func_name,': ',value,')'];  %#ok<AGROW>
        end
    end
    if ~ignore_plot_data(datum{i}, ignore_empties)
        % plot fake data to force the plot to be a datetime, and to be used in the legend
        area(ax, times{i}, nan(size(times{i})), FaceColor=cm.get_color(i), EdgeColor='none', DisplayName=this_label);
        xlim(ax, 'auto');
        this_time = times{i};
        this_y = [bottoms{i}(:), bottoms{i}(:) + datum{i}(:)]';
        patch_group = hggroup(ax);
        patch_group.Annotation.LegendInformation.IconDisplayStyle = 'off';
        for j = 1:length(this_time) - 1
            % Note: dates only work when given as positional arguments
            patch(ax, this_time([j j+1 j+1 j]), this_y([1 1 2 2], j), cm.get_color(i), EdgeColor='none', Parent=patch_group);
        end
    end
    if i == 1
        label_x(ax, disp_xmin, disp_xmax, time_is_date, time_units, start_date);
        ylim(ax, [0, 100]);
        if plot_zero
            show_zero_ylim(ax);
        end
        if ~isempty(ylims)
            ylim(ax, ylims);
        end
        title(ax, description);
        if ~isempty(this_ylabel)
            ylabel(ax, this_ylabel);
            grid(ax, 'on');
            % optionally add second Y axis
            plot_second_units_wrapper(ax, {new_units, unit_conv});
            % plot RMS lines
            if show_rms
                vert_labels = ifelse(~use_mean, [], ["Mean Start Time", "Mean Stop Time"]);
                plot_vert_lines(ax, ix.pts, ShowInLegend=label_vert_lines, Labels=vert_labels);
            end
        end
    end
end

% plot any extra information through a generic callable
if ~isempty(extra_plotter)
    extra_plotter(fig_hand, ax);
end

% add legend at the very end once everything has been done
if ~strcmpi(legend_loc, 'none')
    legend(ax, 'show', Location=legend_loc);
end