function [] = save_zoomed_version(fig, ax, ylims, kwargs)

% SAVE_ZOOMED_VERSION  zooms the Y axis of a plot, and optionally saves the new version to disk.
%
% Input:
%     fig ...... : (scalar) figure handle
%     ax ....... : (scalar) axes handle
%     ylims .... : |opt| (1x2) new Y limits, nothing is done if empty [num]
%     UseDisplay : |opt| (scalar) true/false flag to add TitlePost to the figure name instead of the title, default is true [bool]
%     TitlePost  : |opt| (row) text to add to the end of the name or title, default is ' (Zoomed)' [char]
%     Opts ..... : |opt| (class) plotting options for whether to save the plot, where and as what type, see Opts.m
%
% Output:
%     (None)
%
% Prototype:
%     time = 0:29;
%     data = rand(1, 30);
%     data(11) = 1e5;
%     opts = matspace.plotting.Opts();
%     fig_hand = matspace.plotting.plot_time_history('Data vs Time', time, data, Opts=opts, SecondUnits={'milli', 1e-3});
%     ax = gca(fig_hand);
%     ylims = [-2.0, 2.0];
%     matspace.plotting.save_zoomed_version(fig_hand, ax, ylims, opts=opts);
%
%     % Close plots
%     close(fig_hand);
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2026.
%     2.  Updated in December 2026 to work with only one Y axis, and with empty limits or options.
%     3.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

arguments
    fig
    ax
    ylims (1, :) double {mustBeEmptyOrTwo} = zeros(1, 0)
    kwargs.UseDisplay (1, 1) logical = true
    kwargs.TitlePost {mustBeTextScalar} = ' (Zoomed)'
    kwargs.Opts {mustBeOpts} = []
end

import matspace.plotting.storefig

use_display = kwargs.UseDisplay;
title_post = kwargs.TitlePost;
opts = kwargs.Opts;

if isempty(ylims)
    return
end
orig1 = ylim(ax);
has_right_axis = length(ax.YAxis) > 1 && strcmp(ax.YAxis(2).Visible, 'on');
if has_right_axis
    yyaxis(ax, 'right');
    orig2 = ylim(ax);
    yyaxis(ax, 'left');
    if orig1(1) ~= 0 && orig2(1) ~= 0
        fact = orig2(1) / orig1(1);
    elseif orig1(2) ~= 0 && orig2(2) ~= 0
        fact = orig2(2) / orig1(2);
    else
        error('matspace:plotting:BadLimits', 'Unable to determine scale factor when limits are both zero.');
    end
end
ylim(ax, ylims);
if has_right_axis
    yyaxis(ax, 'right');
    ylim(ax, fact * ylims);
    yyaxis(ax, 'left');
end

if use_display
    fig.Name = [fig.Name,title_post];
else
    title(ax, [char(ax.Title.String),char(title_post)]);
end
% resave zoomed plot
if ~isempty(opts) && ~isempty(opts.save_path) && opts.save_plot
    storefig(fig, opts.save_path, opts.plot_type);
end


%% Subfunctions - mustBeOpts
function [] = mustBeOpts(x)
import matspace.plotting.private.fun_is_opts
if ~isempty(x) && ~fun_is_opts(x)
    throwAsCaller(MException('matspace:plotting:BadOpts', 'Opts must be empty or an Opts class.'));
end


%% Subfunctions - mustBeEmptyOrTwo
function [] = mustBeEmptyOrTwo(x)

if ~isempty(x) && length(x) ~= 2
    throwAsCaller(MException('matspace:plotting:BadLimits', 'Limits must be empty or have exactly two elements.'));
end