function [xlims] = label_x(this_axes, disp_xmin, disp_xmax, time_is_date, time_units, start_date)

% LABEL_X  labels the X axis and applies the display limits.
%
% Input:
%     this_axes .. : (scalar) axes handle
%     disp_xmin .. : (scalar) minimum time to display [num or datetime]
%     disp_xmax .. : (scalar) maximum time to display [num or datetime]
%     time_is_date : (scalar) true/false flag for whether the X axis is dates [bool]
%     time_units . : (row) units of the time vector, or 'datetime' for dates [char]
%     start_date . : (row) text to add to the X label for the date of time zero [char]
%
% Output:
%     xlims : (1x2) resulting limits of the X axis [num or datetime]
%
% Prototype:
%     fig = figure(Visible='off');
%     ax = axes(fig);
%     plot(ax, 0:10, 0:10);
%     xlims = matspace.plotting.private.label_x(ax, 2, 5, false, 'sec', '');
%     assert(isequal(xlims, [2 5]));
%
%     % Close plot
%     close(fig);
%
% See Also:
%     matspace.plotting.disp_xlimits
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.
%     2.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

arguments
    this_axes
    disp_xmin
    disp_xmax
    time_is_date (1, 1) logical
    time_units {mustBeTextScalar}
    start_date {mustBeTextScalar}
end

import matspace.plotting.disp_xlimits

if time_is_date
    xlabel(this_axes, 'Date');
    if time_units ~= "datetime"
        error('matspace:plotting:BadTimeUnits', 'Expected time units of "datetime", not "%s".', time_units);
    end
else
    xlabel(this_axes, ['Time [',time_units,']',start_date]);
    if time_units == "datetime"
        error('matspace:plotting:BadTimeUnits', 'Expected time units of "seconds" or such, not "%s".', time_units);
    end
end
axis(this_axes, 'auto');
disp_xlimits(this_axes, xmin=disp_xmin, xmax=disp_xmax);
xlims = xlim(this_axes);