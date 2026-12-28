function [fig_ax] = create_figure(num_figs, num_rows, num_cols, kwargs)

% CREATE_FIGURE  creates the figures and axes for a plot.
%
% Input:
%     num_figs .. : (scalar) number of figures [num]
%     num_rows .. : (scalar) number of rows of axes in each figure [num]
%     num_cols .. : (scalar) number of columns of axes in each figure [num]
%     Description : |opt| (row) name for the first figure [char]
%     Visible ... : |opt| (row) whether the figure is visible, from {'on', 'off'}, default is 'on' [char]
%     Theme ..... : |opt| (row) figure theme, from {'light', 'dark', 'auto'}, default is 'light' [char]
%
% Output:
%     fig_ax : (1xN) cell array of {figure, axes} pairs
%
% Prototype:
%     fig_ax = matspace.plotting.private.create_figure(1, 2, 1, Description='Test', Visible='off');
%     assert(length(fig_ax) == 2);
%
%     % Close plot
%     close(fig_ax{1}{1});
%
% See Also:
%     matspace.plotting.fig_ax_factory
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

arguments
    num_figs (1, 1) double
    num_rows (1, 1) double
    num_cols (1, 1) double
    kwargs.Description {mustBeTextScalar} = ''
    kwargs.Visible {mustBeMember(kwargs.Visible, ["on", "off"])} = 'on'
    kwargs.Theme {mustBeMember(kwargs.Theme, ["light", "dark", "auto"])} = 'light'
end
description = kwargs.Description;
fig_visible = kwargs.Visible;
fig_theme   = kwargs.Theme;

import matspace.plotting.fig_ax_factory

% Create plots
if num_cols == 1
    fig_ax = fig_ax_factory(NumFigs=num_figs, NumAxes=num_rows, Layout='rows', ...
        ShareX=true, Visible=fig_visible, Theme=fig_theme);
elseif num_rows == 1
    fig_ax = fig_ax_factory(NumFigs=num_figs, NumAxes=num_cols, Layout='cols', ...
        ShareX=true, Visible=fig_visible, Theme=fig_theme);
else
    layout = 'colwise';  % TODO: colwise or rowwise?
    fig_ax = fig_ax_factory(NumFigs=num_figs, NumAxes=[num_rows, num_cols], ...
        Layout=layout, ShareX=true, Visible=fig_visible, Theme=fig_theme);
end
if ~isempty(description)
    temp = fig_ax{1};
    temp{1}.Name = description;
end