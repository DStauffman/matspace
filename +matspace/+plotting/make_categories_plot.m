function [fig_hand] = make_categories_plot(description, time, data, cats, varargin)

% MAKE_CATEGORIES_PLOT  plots data versus time when grouped into categories.
%
% Input:
%     description : (row) text to put on the plot titles [char]
%     time ...... : (1xN) time points [num or datetime]
%     data ...... : (MxN) data points, or cell array of them [num]
%     cats ...... : (1xN) category for each time point [num or enum]
%     varargin .. : (char, value) pairs for other options, from:
%         CatNames ..... : (dictionary) names to use for each category value, default is "Status=" and the value
%         Name ......... : (row) name of the data, used in the legend [char]
%         Elements ..... : (1xM) names of the channels, default is "Channel 1", etc. [string]
%         Units ........ : (row) units of the data [char]
%         TimeUnits .... : (row) units of the time vector, or 'datetime' for dates, default is 'sec' [char]
%         StartDate .... : (row) text to add to the X label for the date of time zero [char]
%         RmsXmin ...... : (scalar) time to start the RMS calculations, default is -inf [num or datetime]
%         RmsXmax ...... : (scalar) time to end the RMS calculations, default is inf [num or datetime]
%         DispXmin ..... : (scalar) minimum time to display, default is -inf [num or datetime]
%         DispXmax ..... : (scalar) maximum time to display, default is inf [num or datetime]
%         MakeSubplots . : (scalar) true/false flag to use subplots instead of separate figures [bool]
%         SingleLines .. : (scalar) true/false flag to plot each category of each channel on its own axes [bool]
%         FigVisible ... : (scalar) true/false flag to show the figure, default is true [bool]
%         ColorMap ..... : (row), (Nx3) or ColorMap class with the colors to use [char or num]
%         UseMean ...... : (scalar) true/false flag to use the mean instead of the RMS, default is false [bool]
%         PlotZero ..... : (scalar) true/false flag to always show zero on the Y axis, default is false [bool]
%         ShowRms ...... : (scalar) true/false flag to show the RMS in the legend, default is true [bool]
%         LegendLoc .... : (row) location of the legend, or 'none', default is 'Best' [char]
%         SecondUnits .. : prefix, scale factor or {label, factor} for a second Y axis [char, num or cell]
%         LegendScale .. : prefix, scale factor or {label, factor} for the legend, default is 'unity' [char, num or cell]
%         YLabel ....... : (row) label for the Y axis, default is built from the description and units [char]
%         YLims ........ : (1x2) limits for the Y axis, default is automatic [num]
%         DataAsRows ... : (scalar) true/false flag for one row (or one column) per channel, default is true [bool]
%         ExtraPlotter . : (function handle) called with the figure and axes to add more to the plot
%         UseZoh ....... : (scalar) true/false flag to plot with a zero-order hold, default is false [bool]
%         LabelVertLines : (scalar) true/false flag to label the RMS start and stop lines in the legend [bool]
%         UseDatashader  : (scalar) true/false flag for datashader, which is not yet implemented [bool]
%         FigAx ........ : (1xN) cell array of {figure, axes} pairs to plot on, default is to create them
%         LogLevel ..... : (scalar) level for how much status information to display, default is 10 [num]
%
% Output:
%     fig_hand : (1xN) figure handles
%
% Prototype:
%     description      = 'Values vs Time';
%     time             = -10:0.1:10;
%     data             = [time + cos(time); ones(size(time))];
%     data(2, 60:85)   = 2;
%     cats             = repmat(matspace.enum.MeasStatus.accepted, size(time));
%     cats(50:100)     = matspace.enum.MeasStatus.rejected;
%     cat_names        = dictionary(0, "rejected", 1, "accepted");
%     name             = '';
%     elements         = strings(1, 0);
%     units            = '';
%     time_units       = 'sec';
%     start_date       = '';
%     rms_xmin         = -inf;
%     rms_xmax         = inf;
%     disp_xmin        = -inf;
%     disp_xmax        = inf;
%     make_subplots    = true;
%     single_lines     = false;
%     color_map        = matspace.plotting.colors.paired();
%     use_mean         = true;
%     plot_zero        = false;
%     show_rms         = true;
%     legend_loc       = 'best';
%     second_units     = '';
%     legend_scale     = '';
%     y_label          = '';
%     data_as_rows     = true;
%     extra_plotter    = [];
%     use_zoh          = false;
%     label_vert_lines = true;
%     use_datashader   = false;
%     fig_ax           = [];
%     fig_hand = matspace.plotting.make_categories_plot(description, time, data, cats, ...
%         CatNames=cat_names, Name=name, Elements=elements, ...
%         Units=units, TimeUnits=time_units, StartDate=start_date, ...
%         RmsXmin=rms_xmin, RmsXmax=rms_xmax, DispXmin=disp_xmin, DispXmax=disp_xmax, ...
%         MakeSubplots=make_subplots, SingleLines=single_lines, ColorMap=color_map, ...
%         UseMean=use_mean, PlotZero=plot_zero, ShowRms=show_rms, LegendLoc=legend_loc, ...
%         SecondUnits=second_units, LegendScale=legend_scale, YLabel=y_label, DataAsRows=data_as_rows, ...
%         ExtraPlotter=extra_plotter, UseZoh=use_zoh, LabelVertLines=label_vert_lines, ...
%         UseDatashader=use_datashader, FigAx=fig_ax);
%
%     % Close plots
%     close(fig_hand);
%
% Change Log:
%     1.  Written by David C. Stauffer in May 2020.
%     2.  Wrapped to the generic do everything version by David C. Stauffer in March 2021.
%     3.  Translated into Matlab by David C. Stauffer in January 2026.
%     4.  Updated by David C. Stauffer in December 2026 to support single lines, and categories that are
%         numeric or don't have names.
%     5.  Updated by David C. Stauffer in December 2026 to return no figures when there is no data.

%% Imports
import matspace.plotting.colors.ColorMap
import matspace.plotting.colors.get_xkcd_colors
import matspace.plotting.plot_second_units_wrapper
import matspace.plotting.private.build_indices
import matspace.plotting.private.calc_rms
import matspace.plotting.private.create_figure
import matspace.plotting.private.draw_lines
import matspace.plotting.private.fun_is_2nd_units
import matspace.plotting.private.fun_is_bool
import matspace.plotting.private.fun_is_bound
import matspace.plotting.private.fun_is_colormap
import matspace.plotting.private.fun_is_data
import matspace.plotting.private.fun_is_extra_plotter
import matspace.plotting.private.fun_is_fig_ax
import matspace.plotting.private.fun_is_lim
import matspace.plotting.private.fun_is_log_level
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

%% Hard-coded values
leg_format  = '%1.3f';
datashader_pts = 2000;  % Plot this many points on top of datashader plots, or skip if fewer exist

%% Parser
% Argument parser
p = inputParser;
addRequired(p, 'Description', @fun_is_text);
addRequired(p, 'Time', @fun_is_time);
addRequired(p, 'Data', @fun_is_data);
addRequired(p, 'Cats', @fun_is_data);  % TODO: any further restrictions or let-ups?
addParameter(p, 'CatNames', configureDictionary("string", "string"), @(x) isa(x, 'dictionary'));
addParameter(p, 'Name', '', @fun_is_text);
addParameter(p, 'Elements', strings(0), @isstring);
addParameter(p, 'Units', '', @fun_is_text);
addParameter(p, 'TimeUnits', 'sec', @fun_is_text);
addParameter(p, 'StartDate', '', @fun_is_text);
addParameter(p, 'RmsXmin', -inf, @fun_is_bound);
addParameter(p, 'RmsXmax', inf, @fun_is_bound);
addParameter(p, 'DispXmin', -inf, @fun_is_bound);
addParameter(p, 'DispXmax', inf, @fun_is_bound);
addParameter(p, 'MakeSubplots', false, @fun_is_bool);
addParameter(p, 'SingleLines', false, @fun_is_bool);
addParameter(p, 'FigVisible', true, @fun_is_bool);
addParameter(p, 'ColorMap', [], @fun_is_colormap);
addParameter(p, 'UseMean', false, @fun_is_bool);
addParameter(p, 'PlotZero', false, @fun_is_bool);
addParameter(p, 'ShowRms', true, @fun_is_bool);
addParameter(p, 'LegendLoc', 'Best', @fun_is_text);
addParameter(p, 'SecondUnits', nan, @fun_is_2nd_units);
addParameter(p, 'LegendScale', 'unity', @fun_is_2nd_units);
addParameter(p, 'YLabel', '', @fun_is_text);
addParameter(p, 'YLims', [], @fun_is_lim);
addParameter(p, 'DataAsRows', true, @fun_is_bool);
addParameter(p, 'ExtraPlotter', [], @fun_is_extra_plotter);
addParameter(p, 'UseZoh', false, @fun_is_bool);
addParameter(p, 'LabelVertLines', false, @fun_is_bool);
addParameter(p, 'UseDatashader', false, @fun_is_bool);
addParameter(p, 'FigAx', [], @fun_is_fig_ax);
addParameter(p, 'LogLevel', 10, @fun_is_log_level);
% do parse
parse(p, description, time, data, cats, varargin{:});
% create some convenient aliases
cat_names        = p.Results.CatNames;
name             = p.Results.Name;
elements         = p.Results.Elements;
units            = p.Results.Units;
time_units       = p.Results.TimeUnits;
start_date       = p.Results.StartDate;
rms_xmin         = p.Results.RmsXmin;
rms_xmax         = p.Results.RmsXmax;
disp_xmin        = p.Results.DispXmin;
disp_xmax        = p.Results.DispXmax;
make_subplots    = p.Results.MakeSubplots;
single_lines     = p.Results.SingleLines;
color_map        = p.Results.ColorMap;
use_mean         = p.Results.UseMean;
plot_zero        = p.Results.PlotZero;
show_rms         = p.Results.ShowRms;
legend_loc       = p.Results.LegendLoc;
second_units     = p.Results.SecondUnits;
legend_scale     = p.Results.LegendScale;
y_label          = p.Results.YLabel;
ylims            = p.Results.YLims;
data_as_rows     = p.Results.DataAsRows;
extra_plotter    = p.Results.ExtraPlotter;
use_zoh          = p.Results.UseZoh;
label_vert_lines = p.Results.LabelVertLines;
use_datashader   = p.Results.UseDatashader;
fig_ax           = p.Results.FigAx;
log_level        = p.Results.LogLevel;
fig_visible      = ifelse(p.Results.FigVisible, 'on', 'off');

%% Hard-coded values
colors = get_xkcd_colors();

%% Processing
[times, datum] = make_time_and_data_lists(time, data, DataAsRows=data_as_rows);
num_channels = length(times);
time_is_date = ~isempty(times) && isdatetime(times{1});

% check for valid data
if isempty(datum)
    if log_level >= 5
        fprintf(1, 'No categories data was provided, so no plot was generated for "%s".\n', description);
    end
    fig_hand = gobjects(1, 0);
    return
end

% optional inputs
if isempty(elements)
    elements = arrayfun(@(x) ['Channel ', int2str(x)], 1:num_channels, UniformOutput=false);
end
if length(elements) ~= num_channels
    error('matspace:plotting:SizeMismatch', 'The given elements need to match the data sizes, got %i and %i.', num_channels, length(elements));
end

% build RMS (or mean) indices and calculate the values
if show_rms
    ix = build_indices(times, rms_xmin, rms_xmax);
end

% create a colormap
cm = ColorMap(color_map);

% Category calculations
[ordered_cats, ordered_names, cat_ix, num_names] = order_categories(cats, cat_names);
num_cats = length(ordered_cats);

% calculate the rms (or mean) values
if show_rms
    data_func = cell(1, num_cats);
    for j = 1:num_cats
        % TODO: handle isinstance(cats, list) case
        ix_cat = cats == ordered_cats(j);
        this_datum = cellfun(@(x) x(ix_cat), datum, UniformOutput=false);
        temp_ix_one = cellfun(@(x) x(ix_cat), ix.one, UniformOutput=false);
        [data_func{j}, func_name] = calc_rms(this_datum, temp_ix_one, UseMean=use_mean);
    end
end

% unit conversion value
[new_units, unit_conv, leg_units, leg_conv] = get_units(units, second_units, legend_scale);

% plotting options
if use_zoh
    plot_func = @plot_zoh;
else
    plot_func = @plot_linear;
end

% get labels
y_labels = get_ylabels(num_channels, y_label, Elements=elements, SingleLines=true, Description=description, Units=units);

if isempty(fig_ax)
    % get the figure titles
    if single_lines
        % one title per axes, in order of all the categories for the first channel, then the second, etc.
        titles = description + " " + reshape(string(elements), 1, []) + " " + ordered_names.';
        titles = reshape(titles, 1, []);
    else
        titles = description + " " + elements;
    end
    % get the number of figures and axes to make
    if make_subplots
        num_figs = 1;
        num_rows = num_channels;
        num_cols = ifelse(single_lines, num_cats, 1);
    else
        num_figs = ifelse(single_lines, num_channels * num_cats, num_channels);
        num_cols = 1;
        num_rows = 1;
    end
    fig_ax = create_figure(num_figs, num_rows, num_cols, Description=description, Visible=fig_visible);
    assert(~isempty(fig_ax));
    if single_lines && make_subplots
        % sort the axes to have one row per channel and one column per category
        positions = cell2mat(cellfun(@(x) x{2}.Position(1:2), fig_ax(:), UniformOutput=false));
        [~, ix_sort] = sortrows(round([-positions(:, 2), positions(:, 1)], 6));
        fig_ax = fig_ax(ix_sort);
    end
    if make_subplots
        fig_hand = fig_ax{1}{1};
        axes_hand = cellfun(@(x) x{2}, fig_ax);
    else
        fig_hand = cellfun(@(x) x{1}, fig_ax);
        axes_hand = cellfun(@(x) x{2}, fig_ax);  % [fig.axes[0:1] for fig in figs]
    end
    if ~single_lines
        temp = arrayfun(@(x) repmat(x, [1 num_cats]), fig_ax, UniformOutput=false);
        fig_ax = [temp{:}];
    end
    for i = 1:length(fig_hand)
        fig_hand(i).Name = titles{i};
    end
end

% Primary plot
datashaders = [];
for i = 1:min([length(times), length(datum)])
    this_time = times{i};
    this_data = datum{i};
    this_ylabel = y_labels{i};
    this_label = elements{i};
    if ~isempty(name)
        this_label = [name,' ',this_label];  %#ok<AGROW>
    end
    this_axes = fig_ax{(i - 1) * num_cats + 1}{2};
    % plot the full underlying line once
    if ~use_datashader || numel(this_time) <= datashader_pts
        plot_func(this_axes, this_time, this_data, ':', DisplayName='', Color=colors.slate, LineWidth=1, HandleVisibility='off');  % , ZOrder=2);
    end
    % plot the data with this category value
    for j = 1:num_cats
        sub_axes = fig_ax{(i - 1) * num_cats + j}{2};
        this_cat_name = char(ordered_names(j));
        if show_rms
            value = num2str(leg_conv * data_func{j}{i}, leg_format);
            if ~isempty(leg_units)
                cat_label = [this_label,' ',this_cat_name,' (',func_name,': ',num2str(value),' ',leg_units,')'];
            else
                cat_label = [this_label,' ',this_cat_name,' (',func_name,': ',num2str(value),')'];
            end
        else
            cat_label = [this_label,' ',this_cat_name];
        end
        this_cats = cats == ordered_cats(j);
        % Note: Use num_names here instead of num_cats so that potentially missing categories
        % won't mess up the color scheme by skipping colors
        this_color = cm.get_color((i - 1) * num_names + cat_ix(j));
        lines = draw_lines(datashaders, this_time(this_cats), this_data(this_cats), plot_func, sub_axes, Symbol='.', ...
            MarkerSize=12, MarkerFaceColor=this_color, Color=this_color, Label=cat_label, ZOrder=3, UseDatashader=use_datashader);
        if ~isempty(lines)
            if ~isempty(datashaders) || ~single_lines
                lines(1).LineStyle = 'none';
            else
                lines(1).LineStyle = '-';
            end
        end
    end
    if single_lines
        subs = cellfun(@(x) x{2}, fig_ax((i - 1) * num_cats + (1:num_cats)));
    else
        subs = this_axes;
    end
    for s = 1:length(subs)
        sub = subs(s);
        xlims = label_x(sub, disp_xmin, disp_xmax, time_is_date, time_units, start_date);
        if single_lines && s == 1
            % include the full underlying line, which is only on the first axes
            zoom_ylim(sub, this_time, this_data, TStart=xlims(1), TFinal=xlims(2));
        else
            zoom_ylim(sub, [], [], TStart=xlims(1), TFinal=xlims(2));
        end
        if plot_zero
            show_zero_ylim(sub)
        end
        if ~isempty(ylims)
            ylim(sub, ylims);
        end
        if ~isempty(this_ylabel) || single_lines
            ylabel(sub, this_ylabel);
            grid(sub, 'on');
            % optionally add second Y axis
            plot_second_units_wrapper(sub, {new_units, unit_conv});
            % plot RMS lines
            if show_rms
                vert_labels = ifelse(~use_mean, strings(1, 0), ["Mean Start Time", "Mean Stop Time"]);
                plot_vert_lines(sub, ix.pts, ShowInLegend=label_vert_lines, Labels=vert_labels);
            end
        end
    end
    if i == 1 && ~single_lines
        title(this_axes, description);
    end
end

if single_lines
    for i = 1:length(fig_hand)
        sgtitle(fig_hand(i), description);
    end
end

% plot any extra information through a generic callable
if ~isempty(extra_plotter)
    for i = 1:length(fig_hand)
        fig = fig_hand(i);
        ax = axes_hand(i);
        extra_plotter(fig, ax);
    end
end

% add legend at the very end once everything has been done
if ~strcmpi(legend_loc, 'none')
    for i = 1:length(axes_hand)
        this_axes = axes_hand(i);
        legend(this_axes, 'show', Location=legend_loc);
    end
end


%% Subfunctions - order_categories
function [ordered_cats, ordered_names, cat_ix, num_names] = order_categories(cats, cat_names)

% ORDER_CATEGORIES  finds the categories in the data and their names, in the order of the given names.

unique_cats = reshape(unique(cats), 1, []);
if numEntries(cat_names) > 0
    all_keys  = reshape(keys(cat_names), 1, []);
    all_names = reshape(string(values(cat_names)), 1, []);
else
    all_keys  = strings(1, 0);
    all_names = strings(1, 0);
end
cat_ix = zeros(1, length(unique_cats));
for i = 1:length(unique_cats)
    this_cat = unique_cats(i);
    ix = [];
    if isenum(this_cat)
        % enumerations can match directly by name
        ix = find(all_names == string(this_cat), 1, 'first');
    end
    if isempty(ix)
        if isstring(all_keys) || isstring(this_cat)
            ix = find(string(all_keys) == string(this_cat), 1, 'first');
        else
            ix = find(double(all_keys) == double(this_cat), 1, 'first');
        end
    end
    if isempty(ix)
        % add any missing names
        all_names(end + 1) = "Status=" + string(this_cat); %#ok<AGROW>
        ix = length(all_names);
    end
    cat_ix(i) = ix;
end
[cat_ix, ix_sort] = sort(cat_ix);
ordered_cats  = unique_cats(ix_sort);
ordered_names = all_names(cat_ix);
num_names     = length(all_names);