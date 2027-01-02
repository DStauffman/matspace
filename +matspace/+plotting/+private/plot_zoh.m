function [line] = plot_zoh(ax, time, data, symbol, varargin)

% PLOT_ZOH  plots a zero-order hold step plot, unless the data is all NaNs.
%
% Input:
%     ax ..... : (scalar) axes handle
%     time ... : (1xN) time points [num or datetime]
%     data ... : (1xN) data points [num]
%     symbol . : (row) line and marker style, such as '.-' [char]
%     varargin : (char, value) pairs of any other options for the stairs command
%
% Output:
%     line : (scalar) line handle, or empty if nothing was plotted
%
% Prototype:
%     fig = figure(Visible='off');
%     ax = axes(fig);
%     line = matspace.plotting.private.plot_zoh(ax, 0:10, rand(1, 11), '.-', DisplayName='Data');
%     assert(isscalar(line));
%
%     % Close plot
%     close(fig);
%
% See Also:
%     matspace.plotting.private.plot_linear
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

try
    if all(isnan(data))
        line = [];
        return
    end
catch % TypeError
    % no-op  % likely categorical data that cannot be safely coerced to NaNs
end
line = stairs(ax, time, data, symbol, varargin{:});