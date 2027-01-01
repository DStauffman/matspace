function [fig] = plot_histogram(description, data, bins, varargin)

% PLOT_HISTOGRAM  creates a histogram plot of the given data and bins.
%
% Input:
%     description : (row) text to put on the plot titles [char]
%     data ...... : (1xN) data to put into the bins, must be empty if using Counts [num or datetime]
%     bins ...... : (1xA) boundaries of the bins [num or datetime]
%     varargin .. : (char, value) pairs for other options, from:
%         Counts ......... : (1xB) already processed counts to use instead of data [num]
%         Opts ........... : (class) plotting options, see Opts.m for more information
%         Color .......... : (row) color of the bars, default is '#1f77b4' [char]
%         XLabel ......... : (row) label for the X axis, default is 'Data' [char]
%         YLabel ......... : (row) label for the Y axis, default is 'Number' [char]
%         SecondYLabel ... : (row) label for the second Y axis, default is 'Distribution [%]' [char]
%         XLim ........... : (1x2) limits for the X axis, default is automatic [num or datetime]
%         Units .......... : (row) units to put on the X axis [char]
%         Formatter ...... : (row) format for the CDF values in the legend, default is '%.3g' [char]
%         NormalizeSpacing : (scalar) true/false flag to draw all the bins with the same width, default is false [bool]
%         UseExactCounts . : (scalar) true/false flag to only count values that exactly equal the bins, default is false [bool]
%         ShowCdf ........ : (scalar) true/false flag to draw the cumulative distribution (CDF), default is false [bool]
%         CdfX ........... : (1xC) X values at which to draw lines on the CDF, labeled with the percentage of
%             the data that is less than or equal to them [num or datetime]
%         CdfY ........... : (1xD) CDF values at which to draw lines, from 0 to 1, labeled with the first data
%             point where it gets there [num]
%         CdfColormap .... : (row), (Nx3) or ColorMap class with the colors for the CDF lines [char or num]
%         CdfSameAxis .... : (scalar) true/false flag to draw the CDF on the same axes, default is false [bool]
%         CdfRoundToBin .. : (scalar) true/false flag to round the CDF to the bin edges, default is false [bool]
%         FigAx .......... : (1xN) cell array of {figure, axes} pairs to plot on, default is to create them
%         SkipSetupPlots . : (scalar) true/false flag to skip the setup_plots step, default is false [bool]
%         LegendLoc ...... : (row) location of the legend, default is from Opts [char]
%         FigVisible ..... : (scalar) true/false flag to show the figure, default is from Opts [bool]
%         CaseName ....... : (row) name of the case, overrides Opts [char]
%         SavePlot ....... : (scalar) true/false flag to save the plot, overrides Opts [bool]
%         SavePath ....... : (row) folder to save the plot to, overrides Opts [char]
%         Classify ....... : (row) classification to put on the plot, overrides Opts [char]
%
% Output:
%     fig : (scalar) figure handle
%
% Prototype:
%     description = 'Histogram';
%     data = [0.5, 3.3, 1.0, 1.5, 1.5, 1.75, 2.5, 2.5];
%     bins = [0.0, 1.0, 2.0, 3.0, 5.0, 7.0];
%     fig_hand = matspace.plotting.plot_histogram(description, data, bins);
%
%     % With CDF
%     fig2 = matspace.plotting.plot_histogram(description, data, bins, ShowCdf=true, CdfY=0.5);
%
%     % Close plots
%     close(fig_hand);
%     close(fig2);
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2021.
%     2.  Translated into Matlab by David C. Stauffer in 2026.
%     3.  Updated in December 2026 to correctly use all the options that override the ones in Opts.
%     4.  Updated by David C. Stauffer in December 2026 to show dates on the X axis, and to allow dates with the CDF.
%     5.  Updated by David C. Stauffer in December 2026 to match the Python version of the CDF, including with
%         normalized spacing, and without showing the CDF itself.
%     6.  Updated by David C. Stauffer in December 2026 to draw any data outside the bins as its own bar.

%% Imports
import matspace.plotting.colors.ColorMap
import matspace.plotting.colors.get_xkcd_colors
import matspace.plotting.get_factors
import matspace.plotting.Opts
import matspace.plotting.plot_rms_lines
import matspace.plotting.plot_second_yunits
import matspace.plotting.private.create_figure
import matspace.plotting.private.fun_is_bool
import matspace.plotting.private.fun_is_colormap
import matspace.plotting.private.fun_is_fig_ax
import matspace.plotting.private.fun_is_opts
import matspace.plotting.private.fun_is_text
import matspace.plotting.private.override_opts
import matspace.plotting.setup_plots
import matspace.plotting.show_zero_ylim
import matspace.plotting.whitten
import matspace.stats.intersect2
import matspace.utils.ifelse

%% Parser
% Validation functions
fun_is_empty_or_len2 = @(x) (isempty(x) || length(x) == 2);
% Argument parser
p = inputParser;
addParameter(p, 'Counts', [], @isnumeric);
addParameter(p, 'Opts', Opts, @fun_is_opts);
addParameter(p, 'Color', '#1f77b4', @ischar);
addParameter(p, 'XLabel', 'Data', @ischar);
addParameter(p, 'YLabel', 'Number', @ischar);
addParameter(p, 'SecondYLabel', 'Distribution [%]', @ischar);
addParameter(p, 'XLim', [], fun_is_empty_or_len2);
addParameter(p, 'Units', '', @ischar);
addParameter(p, 'Formatter', '%.3g', @ischar);
addParameter(p, 'NormalizeSpacing', false, @islogical);
addParameter(p, 'UseExactCounts', false, @islogical);
addParameter(p, 'ShowCdf', false, @islogical);
addParameter(p, 'CdfX', [], @(x) isnumeric(x) || isdatetime(x));
addParameter(p, 'CdfY', [], @isnumeric);
addParameter(p, 'CdfColormap', [], @fun_is_colormap);
addParameter(p, 'CdfSameAxis', false, @islogical);
addParameter(p, 'CdfRoundToBin', false, @islogical);
addParameter(p, 'FigAx', [], @fun_is_fig_ax);
addParameter(p, 'SkipSetupPlots', false, @islogical);
addParameter(p, 'LegendLoc', '', @ischar);
addParameter(p, 'FigVisible', true, @islogical);
addParameter(p, 'CaseName', '', @fun_is_text);
addParameter(p, 'SavePlot', false, @fun_is_bool);
addParameter(p, 'SavePath', '', @fun_is_text);
addParameter(p, 'Classify', '', @fun_is_text);

parse(p, varargin{:});
counts            = p.Results.Counts;
opts              = p.Results.Opts;
color             = p.Results.Color;
x_label           = p.Results.XLabel;
y_label           = p.Results.YLabel;
second_y_label    = p.Results.SecondYLabel;
x_lim             = p.Results.XLim;
units             = p.Results.Units;
formatter         = p.Results.Formatter;
normalize_spacing = p.Results.NormalizeSpacing;
use_exact_counts  = p.Results.UseExactCounts;
show_cdf          = p.Results.ShowCdf;
cdf_x             = p.Results.CdfX;
cdf_y             = p.Results.CdfY;
cdf_colormap      = p.Results.CdfColormap;
cdf_same_axis     = p.Results.CdfSameAxis;
cdf_round_to_bin  = p.Results.CdfRoundToBin;
fig_ax            = p.Results.FigAx;
skip_setup_plots  = p.Results.SkipSetupPlots;
legend_loc        = p.Results.LegendLoc;
fig_visible       = ifelse(p.Results.FigVisible, 'on', 'off');
% use any overrides instead of the values in opts
opts = override_opts(opts, rmfield(p.Results, p.UsingDefaults));
if ~opts.show_plot && ismember('FigVisible', p.UsingDefaults)
    fig_visible = 'off';
end

% data checks (do before any figures are generated)
using_cdf = show_cdf || ~isempty(cdf_x) || ~isempty(cdf_y);
if using_cdf && ~cdf_round_to_bin && isempty(data)
    error('matspace:plotting:CdfNeedsData', 'CDF bins must be rounded to the bin edges if you specified counts instead of data.');
end
% convert inputs
num_cdf_x = length(cdf_x);
num_cdf_y = length(cdf_y);
num_cdf = double(show_cdf);
if ~isempty(units)
    unit_pad = ' ';
else
    unit_pad = '';
end
if isempty(legend_loc)
    legend_loc = opts.leg_spot;
end
if isempty(counts)
    if isempty(data)
        error('matspace:plotting:NoData', 'Either data or counts must be given.');
    end
    data_size = numel(data);
    if use_exact_counts
        counts = nan(size(bins));
        for i = 1:length(bins)
            this_bin = bins(i);
            counts(i) = nnz(data == this_bin);
        end
    else
        % TODO: optionally make this error if not including 100% of the data (to match python code)?
        counts = histcounts(data, bins);
    end
    missing = data_size - sum(counts, 'All');
else
    if ~isempty(data)
        error('matspace:plotting:DataAndCounts', 'The data must be empty when using counts.');
    end
    data_size = sum(counts);
    missing = 0;
end
assert(~isempty(counts), 'counts should always be set from this point forward.');
num = numel(bins);
if use_exact_counts
    data_bins = 1:num + 1;
else
    % edges in the units of the data, without any infinities
    data_bins = bins;
    is_inf = isinf(data_bins);
    if any(is_inf)
        if isdatetime(data_bins)
            is_pos = posixtime(data_bins) > 0;
            limits = datetime([-1e10 1e10], ConvertFrom='datenum', TimeZone=data_bins.TimeZone);
        else
            is_pos = data_bins > 0;
            limits = [-1e10 1e10];
        end
        if ~isempty(data)
            % replace with the furthest data, but without going past any of the other bins
            limits = [reshape(data, 1, []), reshape(data_bins(~is_inf), 1, [])];
        end
        data_bins(is_inf & is_pos) = max(limits);
        data_bins(is_inf & ~is_pos) = min(limits);
    end
end
if normalize_spacing || use_exact_counts
    if isdatetime(bins)
        xlab = string(bins);
    else
        xlab = string(arrayfun(@num2str, bins, UniformOutput=false));
    end
    if use_exact_counts
        num = num + 1;
    end
    if missing > 0
        xlab(end+1) = "Unbinned Data";
    end
    plotting_bins = 1:num;
else
    plotting_bins = data_bins;
end
if missing > 0
    % put the unbinned data in an extra bar after the last bin, using the average width of the bins
    unbinned_width = (max(plotting_bins) - min(plotting_bins)) / (numel(plotting_bins) - 1);
    if unbinned_width == 0
        unbinned_width = 1;
    end
    unbinned_edges = plotting_bins(end) + [0 unbinned_width];
    unbinned_center = plotting_bins(end) + unbinned_width / 2;
end
% create plot
if isempty(fig_ax) || isempty(fig_ax{1})
    fig_ax = create_figure(1, 1, 1, Description=description, Visible=fig_visible);
end
fig = fig_ax{1}{1};
ax = fig_ax{1}{2};
sgt_hand = findall(fig, 'Type', 'subplottext');
if isempty(sgt_hand)
    fig.Name = description;
else
    fig.Name = sgt_hand.String;
end
hold(ax, 'on');
title(ax, description);
patch_group = hggroup(ax);
for i = 1:num - 1
    % Note: dates only work when given as positional arguments
    patch(ax, plotting_bins([i i+1 i+1 i]), [0 0 counts(i) counts(i)], 'k', FaceColor=color, EdgeColor='k', Parent=patch_group);
end
if missing > 0
    patch(ax, unbinned_edges([1 2 2 1]), [0 0 missing missing], 'k', FaceColor=color, EdgeColor='k', Parent=patch_group);
    if ~normalize_spacing && ~use_exact_counts
        % label the bar directly, as the X axis is in the units of the data
        text(ax, unbinned_center, 0, ' Unbinned Data', Rotation=90, Clipping='on');
    end
end
grid(ax, 'on');
xlabel(ax, ifelse(~isempty(units), x_label + " [" + units + "]", x_label));
ylabel(ax, y_label);
if isempty(x_lim)
    if missing > 0
        xlim(ax, [min(plotting_bins), unbinned_edges(2)]);
    else
        xlim(ax, [min(plotting_bins), max(plotting_bins)]);
    end
else
    xlim(ax, x_lim);
end
if cdf_same_axis
    ylim(ax, [0 data_size]);
else
    ylim(ax, [0 1.05 * max([max(counts), missing])]);
end
if normalize_spacing && ~use_exact_counts
    if missing > 0
        xticks(ax, [plotting_bins, unbinned_center]);
    else
        xticks(ax, plotting_bins);
    end
    xticklabels(ax, xlab);
elseif use_exact_counts
    if missing > 0
        xticks(ax, plotting_bins + 0.5);
    else
        xticks(ax, plotting_bins(1:end-1) + 0.5);
    end
    xticklabels(ax, xlab);
end
plot_second_yunits(ax, second_y_label, 100 / data_size);
% Optionally add CDF information
color_ix = 1;
if using_cdf
    % prepare the colormap
    if isempty(cdf_colormap)
        colors = get_xkcd_colors();
        cdf_colormap = [repmat(colors.grass_green, [num_cdf 1]); repmat(colors.red, [num_cdf_x 1]); repmat(colors.hot_magenta, [num_cdf_y 1])];
    end
    cm = ColorMap(cdf_colormap);
    % create fake items to add to legend
    area(ax, plotting_bins([1 1]), [nan nan], FaceColor=color, EdgeColor='none', DisplayName='PDF');
    % create the CDF
    % which starts at zero on the left side of the plot, and uses its location in the units of the data
    if cdf_round_to_bin
        cdf = [0, cumsum(reshape(counts, 1, []))] ./ data_size;
        cdf_bin = reshape(data_bins, 1, []);
    else
        sorted_data = sort(reshape(data, 1, []));
        cdf = (0:data_size) ./ data_size;
        if use_exact_counts
            cdf_bin = sorted_data([1 1:end]);
        else
            cdf_bin = [data_bins(1), sorted_data];
        end
    end
    % convert from the units of the data to the location on the plot
    if normalize_spacing
        get_x_loc = @(x) interp_bins(x, data_bins, plotting_bins);
    else
        get_x_loc = @(x) x;
    end
    % scale the CDF to the full height of the plot
    cdf_scale = ax.YLim(2);
end
if show_cdf
    % plot the CDF
    if ~cdf_same_axis
        ax3 = axes(fig);
        % Note: these axes only show the scale, as the CDF is plotted on ax to line up with the bars
        ax3.XAxis.Visible = 'off';
        ax3.PickableParts = 'none';
        ax3.YAxisLocation = 'right';
        ax3.Position = ax.Position .* [1 1 1.06 1];
        ylim(ax3, [0 100]);
        ax3.Color = 'none';
        ax3.YColor = cm.get_color(color_ix);
        ylabel(ax3, 'CDF Distribution [%]');
        % keep the scale correct when zooming or panning
        ax.YAxis(1).LimitsChangedFcn = @(~, event) ylim(ax3, 100 / cdf_scale * event.NewLimits);
        % leave the original axes as the current ones
        fig.CurrentAxes = ax;
    end
    x_loc = get_x_loc(cdf_bin);
    y_loc = cdf_scale * cdf;
    if cdf_round_to_bin
        % step at the start of each bin instead of at the end
        x_loc = x_loc([1 1:end]);
        y_loc = y_loc([1:end end]);
    end
    stairs(ax, x_loc, y_loc, LineStyle='-', Color=cm.get_color(color_ix), DisplayName='CDF');
    color_ix = color_ix + 1;
end
for i = 1:length(cdf_x)
    this_x = cdf_x(i);
    if cdf_round_to_bin
        % use the next bin edge, or the last one if past the end
        this_ix = find([cdf_bin(1:end-1) >= this_x, true], 1, 'first');
        this_bin = get_x_loc(cdf_bin(this_ix));
    else
        % use the amount of data that is less than or equal to this value
        this_ix = nnz(sorted_data <= this_x) + 1;
        this_bin = get_x_loc(this_x);
    end
    this_cdf = cdf(this_ix);
    this_label = [format_value(this_x, formatter),unit_pad,char(units),'=',num2str(100 * this_cdf, formatter),'%'];
    yline(ax, cdf_scale * this_cdf, Color=cm.get_color(color_ix), DisplayName=this_label);
    plot(ax, this_bin, cdf_scale * this_cdf, Marker='o', MarkerEdgeColor=cm.get_color(color_ix), ...
        MarkerFaceColor='none', HandleVisibility='off');
    color_ix = color_ix + 1;
end
for i = 1:length(cdf_y)
    this_cdf = cdf_y(i);
    % use the last point if it never gets there, such as from round-off
    this_ix = find([cdf(1:end-1) >= this_cdf, true], 1, 'first');
    this_label = [num2str(100 * this_cdf, formatter),'%=',format_value(cdf_bin(this_ix), formatter),unit_pad,char(units)];
    this_bin = get_x_loc(cdf_bin(this_ix));
    xline(ax, this_bin, Color=cm.get_color(color_ix), DisplayName=this_label);
    plot(ax, this_bin, cdf_scale * cdf(this_ix), Marker='x', Color=cm.get_color(color_ix), HandleVisibility='off');
    color_ix = color_ix + 1;
end
if using_cdf
    % Add a legend now, since there is something to display
    %[handles, labels] = ax.get_legend_handles_labels();
    %handles.insert(0, p);
    %labels.insert(0, 'PDF');
    legend(ax, 'show', Location=legend_loc);
end
if ~skip_setup_plots
    setup_plots(fig, opts);
end


%% Subfunctions - format_value
function [text] = format_value(value, formatter)

% FORMAT_VALUE  converts a number or date to text for use in the legend.

if isdatetime(value)
    text = char(value);
else
    text = num2str(value, formatter);
end


%% Subfunctions - interp_bins
function [loc] = interp_bins(x, data_bins, plotting_bins)

% INTERP_BINS  finds the location on the plot, while allowing for bins with no width, unlike interp1.

loc = zeros(size(x));
for i = 1:numel(x)
    ix = nnz(data_bins <= x(i));
    if ix == 0
        loc(i) = plotting_bins(1);
    elseif ix == length(data_bins)
        loc(i) = plotting_bins(end);
    else
        frac = (x(i) - data_bins(ix)) / (data_bins(ix + 1) - data_bins(ix));
        loc(i) = plotting_bins(ix) + frac * (plotting_bins(ix + 1) - plotting_bins(ix));
    end
end