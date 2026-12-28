function [ignore] = ignore_plot_data(data, ignore_empties, col)

% IGNORE_PLOT_DATA  determines whether to ignore the given data when plotting.
%
% Input:
%     data ......... : (NxM) data to plot or ignore [num]
%     ignore_empties : |opt| (scalar) true/false flag to potentially ignore empties, default is false [bool]
%     col .......... : |opt| (scalar) column to look at, if not given, then use the entire matrix [num]
%
% Output:
%     ignore : (scalar) true/false flag for whether the data is empty or all zeros/NaNs, and should be ignored [bool]
%
% Prototype:
%     data = zeros([3, 10]);
%     ignore_empties = true;
%     col = 2;
%     ignore = matspace.plotting.ignore_plot_data(data, ignore_empties, col);
%     assert(ignore);
%
% Change Log:
%     1.  Written by David C. Stauffer in April 2017.
%     2.  Translated into Matlab by David C. Stauffer in January 2026.

switch nargin
    case 1
        ignore_empties = false;
        use_col = false;
    case 2
        use_col = false;
    case 3
        use_col = true;
    otherwise
        error('matspace:UnexpectedNargin', 'Unexpected number of inputs: "%i"', nargin);
end

% if we are not ignoring empties then never ignore
if ~ignore_empties
    ignore = false;
    return
end
% if data is empty, ignore it
if isempty(data) || (iscell(data) && all(cellfun(@isempty, data)))
    ignore = true;
    return
end
% otherwise determine if ignoring by seeing if data is all zeros or nans
if ~use_col
    ignore = all(data == 0 | isnan(data), 'all');
else
    ignore = all((data(:, col) == 0) | isnan(data(:, col)));
end