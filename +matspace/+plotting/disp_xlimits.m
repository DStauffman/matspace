function [] = disp_xlimits(fig_or_axis, kwargs)

% DISP_XLIMITS  sets the X limits to the given minimum and maximum, without expanding them.
%
% Input:
%     fig_or_axis : (1xN) figure or axes handles to process
%     XMin ...... : |opt| (scalar) minimum X value, ignored if it is not the same type as the axis [num or datetime]
%     XMax ...... : |opt| (scalar) maximum X value, ignored if it is not the same type as the axis [num or datetime]
%
% Output:
%     (None)
%
% Prototype:
%     fig = figure(Name='Figure Title');
%     ax = axes(fig);
%     x = 0:0.1:10;
%     y = sin(x);
%     plot(ax, x, y);
%     title(ax, 'X vs Y');
%     xmin = 2;
%     xmax = 5;
%     matspace.plotting.disp_xlimits(fig, XMin=xmin, XMax=xmax);
%
%     % close plot
%     close(fig);
%
% Change Log:
%     1.  Written by David C. Stauffer in August 2015.
%     2.  Modified by David C. Stauffer in May 2020 to come out of setup_plots and into lower level
%         routines.
%     3.  Updated in December 2026 to apply numeric limits, and not just datetimes.
%     4.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

arguments
    fig_or_axis
    kwargs.XMin (1, 1) {mustBeDoubleOrDatetime} = -inf;
    kwargs.XMax (1, 1) {mustBeDoubleOrDatetime} = inf;
end
xmin = kwargs.XMin;
xmax = kwargs.XMax;

% loop through items and collect axes
ax = gobjects(1, 0);
for i = 1:length(fig_or_axis)
    this = fig_or_axis(i);
    if isa(this, 'matlab.ui.Figure')
        axes = findall(this, 'type', 'axes');
        ax = [ax, axes(:)']; %#ok<AGROW>
    elseif isa(this, 'matlab.graphics.axis.Axes')
        ax(end + 1) = this; %#ok<AGROW>
    else
        error('matspace:plotting:BadFigure', 'Unexpected item that is neither a figure nor axes.');
    end
end
% loop through axes
for i = 1:length(ax)
    this_axis = ax(i);
    % get xlimits for this axis
    %  this_axis.autoscale()
    xlims = xlim(this_axis);
    old_xmin = xlims(1);
    old_xmax = xlims(2);
    % set the new limits, ignoring any that aren't finite or can't be compared to this axis
    new_xmin = old_xmin;
    new_xmax = old_xmax;
    if isfinite(xmin) && isdatetime(xmin) == isdatetime(old_xmin)
        new_xmin = max([xmin, old_xmin]);
    end
    if isfinite(xmax) && isdatetime(xmax) == isdatetime(old_xmax)
        new_xmax = min([xmax, old_xmax]);
    end
    % check for limits that don't overlap with this axis
    if new_xmin >= new_xmax
        warning('matspace:plotting:BadDispLimits', 'The display limits do not overlap with the plot, so they were not used.');
        continue
    end
    % modify xlimits (if any changes)
    if old_xmin ~= new_xmin || old_xmax ~= new_xmax
        xlim(this_axis, [new_xmin, new_xmax]);
    end
end


%% Subfunctions - mustBeDoubleOrDatetime
function [] = mustBeDoubleOrDatetime(x)

if ~isnumeric(x) && ~isdatetime(x)
    throwAsCaller(MException('matspace:plotting:BadTimeValue', 'Input must be numeric or datetime.'))
end