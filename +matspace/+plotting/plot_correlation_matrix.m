function [fig_hand] = plot_correlation_matrix(data, labels, units, kwargs)

% PLOT_CORRELATION_MATRIX  visually plots a correlation matrix.
%
% Input:
%     data ...... : (NxN) correlation matrix [any]
%     labels .... : {Nx1} of char labels to put on plot
%     units ..... :
%     varargin ......... : (char, value) pairs for other options, from:
%         Opts ......... : (class) optional plotting commands, see Opts.m for more information
%         MatrixName     : name of the matrix to put on the title, default is 'Correlation Matrix'
%         CMin           : minimum numeric value for the colormap, default is 0
%         CMax           : maximum numeric value for the colormap, default is 1
%         PlotLowerOnly  : plot below diag lower triangle of symmetric matrix, default is true
%         LabelValues    : whether to label the numeric values on the boxes, default is false
%         XLabRot        :
%         ColorMap       : colormap to use on plot, default is 'cool'
%         PlotBorder     : whether to plot a border on each box, default is true
%         LegendScale    :
%         FigAx          :
%         SkipSetupPlots :
%         FigVisible     : whether to show the figure, default is the show_plot value in Opts
%         CaseName       : (char) name of the case, overrides the value in Opts
%         SavePlot       : (scalar) true/false flag to save the plot, overrides the value in Opts
%         SavePath       : (char) folder to save the plot to, overrides the value in Opts
%         Classify       : (char) classification to put on the plot, overrides the value in Opts
%
% Output:
%     fig_hand ......... : (scalar) figure handles [num]
%
% Prototype:
%     data   = rand(10,10);
%     labels = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"];
%     data   = bsxfun(@rdivide,data,realsqrt(sum(data.^2,1)));
%     f1     = matspace.plotting.plot_correlation_matrix(data, labels);
%
%     data   = [0.1 -0.2 0.3; -0.6 -0.5 0];
%     labels = {{'X1','X2','X3'},{'Y1','Y2'}};
%     f2     = matspace.plotting.plot_correlation_matrix(data, labels);
%
%     f3     = matspace.plotting.plot_correlation_matrix(data, MatrixName='Covariance Matrix');
%
%     % clean up
%     close([f1 f2 f3]);
%
% See Also:
%     (None)
%
% Notes:
%     1.  For square symmetric matrices, only the lower half of diagonal is plotted, depending on
%         the current settings.
%
% Change Log:
%     1.  Written by David C. Stauffer in June 2014.
%     2.  Updated to accept varargin for lots of other options in March 2016.
%     3.  Updated by David C. Stauffer in April 2020 to put into a package.
%     4.  Updated in December 2026 to correctly use all the options that override the ones in Opts.
%     5.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

%% Arguments
arguments
    data (:, :) double
    labels (1, :) {mustBeLabels} = strings(1, 0)
    units {mustBeScalarOrEmptyText} = ''
    kwargs.Opts {mustBeOpts} = Opts()
    kwargs.MatrixName {mustBeTextScalar} = 'Correlation Matrix'
    kwargs.CMin (1, 1) double = 0
    kwargs.CMax (1, 1) double = 1
    kwargs.XLabel {mustBeScalarOrEmptyText} = ''
    kwargs.YLabel {mustBeScalarOrEmptyText} = ''
    kwargs.PlotLowerOnly (1, 1) logical = true
    kwargs.LabelValues (1, 1) logical = false
    kwargs.XLabRot (1, 1) double = 90
    kwargs.ColorMap {mustBeColorMap} = []
    kwargs.PlotBorder (1, 1) logical = true
    kwargs.LegendScale {mustBe2ndUnits} = 'unity'
    kwargs.FigAx {mustBeFigAx} = []
    kwargs.SkipSetupPlots (1, 1) logical = false
    kwargs.FigVisible (1, 1) logical
    kwargs.CaseName {mustBeTextScalar}
    kwargs.SavePlot (1, 1) logical
    kwargs.SavePath {mustBeTextScalar}
    kwargs.Classify {mustBeTextScalar}
end
% Parser
opts             = kwargs.Opts;
matrix_name      = kwargs.MatrixName;
cmin             = kwargs.CMin;
cmax             = kwargs.CMax;
x_label          = kwargs.XLabel;
y_label          = kwargs.YLabel;
plot_lower_only  = kwargs.PlotLowerOnly;
label_values     = kwargs.LabelValues;
x_lab_rot        = kwargs.XLabRot;
color_map        = kwargs.ColorMap;
plot_borders     = kwargs.PlotBorder;
legend_scale     = kwargs.LegendScale;
fig_ax           = kwargs.FigAx;
skip_setup_plots = kwargs.SkipSetupPlots;
if isempty(opts)
    opts = Opts();
end
% use any overrides instead of the values in opts
opts = override_opts(opts, kwargs);
if isfield(kwargs, 'FigVisible')
    fig_visible = ifelse(kwargs.FigVisible, 'on', 'off');
else
    fig_visible = ifelse(opts.show_plot, 'on', 'off');
end
if isempty(color_map)
    cm = ColorMap(opts.colormap);
else
    cm = ColorMap(color_map);
end

[new_units, scale] = get_unit_conversion(legend_scale, units);

%% Imports
import matspace.plotting.colors.ColorMap
import matspace.plotting.get_unit_conversion
import matspace.plotting.Opts
import matspace.plotting.private.create_figure
import matspace.plotting.private.override_opts
import matspace.plotting.setup_plots
import matspace.utils.ifelse

%% Hard-coded defaults
box_size  = 1;
precision = 1e-12;

%% Process data
% get sizes
[n,m] = size(data);

%% Check labels
if isempty(labels) || (isstring(labels) && isscalar(labels) && strlength(labels) == 0)
    xlab = num2cell(1:m);
    ylab = num2cell(1:n);
else
    if iscell(labels)
        xlab = labels{1};
        ylab = labels{2};
    else
        xlab = labels;
        ylab = labels;
    end
end
% check lengths
if length(xlab) ~= m || length(ylab) ~= n
    error('matspace:plotting:BadLabelSize', 'Incorrecly sized labels.');
end

%% Determine if symmetric
if m == n && all(all(abs(data - data') < precision))
    is_symmetric = true;
else
    is_symmetric = false;
end
plot_lower_only  = plot_lower_only && is_symmetric;

%% Override color ranges based on data
% test if in -1 to 1 range instead of 0 to 1
if all(all(data >= -1 + precision)) && any(any(data <= -precision)) && cmin == 0 && cmax == 1
    cmin = -1;
end
% test if outside the cmin to cmax range, and if so, adjust range.
temp = min(min(data));
if temp < cmin
    cmin = temp;
end
temp = max(max(data));
if temp > cmax
    cmax = temp;
end

%% Create plots
this_title = [matrix_name,ifelse(~isempty(new_units), [' [',new_units,']'], '')];
if isempty(fig_ax) || isempty(fig_ax{1})
    fig_ax = create_figure(1, 1, 1, Description=this_title, Visible=fig_visible);
    fig_hand = fig_ax{1}{1};
    ax = fig_ax{1}{2};
    ax.Color = 'none';
else
    fig_hand = fig_ax{1}{1};
    ax = fig_ax{1}{2};
end
% set title
title(this_title);
% set hold on, since doing lots of patches
hold(ax, 'on');
% get border color
border_color = ifelse(plot_borders, 'k', 'none');
% loop through and plot each element with a corresponding color
for i = 1:m
    for j = 1:n
        if ~plot_lower_only || i <= j
            patch(i+box_size*[-1 -1 0 0], j+box_size*[-1 0 0 -1], scale * data(j,i), 'edgecolor', border_color);
        end
        if label_values
            text(box_size*i - box_size/2, box_size*j - box_size/2, num2str(scale * data(j,i),'%.2g'), ...
                'Units', 'data', 'HorizontalAlignment', 'center', 'FontSize', 12, 'interpreter', 'none');
        end
    end
end
% set color limits and colormap and display colorbar
clim(scale*[cmin cmax]);
colormap(cm.cmap);
colorbar('location', 'EastOutside');
% make square
axis(ax, 'equal');
% set limits and tick labels
xlim([0 m]);
ylim([0 n]);
% reverse the y axis
set(ax, 'YDir', 'reverse');
set(ax, 'XTick', (1:m)-box_size/2);
set(ax, 'YTick', (1:n)-box_size/2);
set(ax, 'TickLabelInterpreter', 'none');
set(ax, 'XTickLabel', xlab);
set(ax, 'YTickLabel', ylab);
% rotate x tick labels
a = get(ax, 'XTickLabel');
set(ax, 'XTickLabel', []);
b = get(ax, 'XTick');
text(b, repmat(n+1/5*box_size, length(b), 1), a, 'HorizontalAlignment', 'left', 'rotation', x_lab_rot, ...
    'interpreter', 'none');
% label axes
xlabel(ax, x_label);
ylabel(ax, y_label);

%% Setup plots
if ~skip_setup_plots
    setup_plots(fig_hand, opts);
end


%% Subfunctions - mustBeOpts
function mustBeOpts(x)
import matspace.plotting.private.fun_is_opts
if ~fun_is_opts(x)
    throwAsCaller(MException('matspace:plotting:BadOpts','Opts must be empty, a struct, or Opts class.'));
end


%% Subfunctions - mustBeColorMap
function mustBeColorMap(x)
import matspace.plotting.private.fun_is_colormap
if ~fun_is_colormap(x)
    throwAsCaller(MException('matspace:plotting:BadColorMap', 'ColorMap must be a valid name or 3xN matrix or ColorMap class.'));
end


%% Subfunctions - mustBeLabels
function mustBeLabels(x)
if isempty(x)
    return
end
if ~isstring(x) && (~iscell(x) || length(x) ~= 2)
    throwAsCaller(MException('matspace:plotting:BadLabels', 'Labels must be a string array, or a two element cell array of string arrays.'));
end


%% Subfunctions - mustBe2ndUnits
function mustBe2ndUnits(x)
import matspace.plotting.private.fun_is_2nd_units
if ~fun_is_2nd_units(x)
    throwAsCaller(MException('matspace:plotting:BadLegScale', 'Legend Scale is not valid.'));
end


%% Subfunctions - mustBeFigAx
function mustBeFigAx(x)
import matspace.plotting.private.fun_is_fig_ax
if ~fun_is_fig_ax(x)
    throwAsCaller(MException('matspace:plotting:BadFigAx', 'FigAx input is not valid.'));
end

%% mustBeScalarOrEmptyText
function mustBeScalarOrEmptyText(x)

if isempty(x)
    return
end

if ischar(x)
    bad = ~isvector(x);
elseif isstring(x)
    bad = ~isscalar(x);
else
    bad = true;
end
if bad
    throwAsCaller(MException('matspace:plotting:BadText', 'Text input is not valid.'));
end