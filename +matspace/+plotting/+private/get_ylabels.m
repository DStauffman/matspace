function [ylabels] = get_ylabels(num_channels, y_label, kwargs)

% GET_YLABELS  builds the list of Y labels for each channel.
%
% Input:
%     num_channels : (scalar) number of channels [num]
%     y_label .... : (row) label to use, or cell array of labels, if empty, then build them from the other inputs [char or cell]
%     Elements ... : (1xM) names of the channels [string]
%     SingleLines  : (scalar) true/false flag to plot only one channel per axes [bool]
%     Description  : (row) description of the plot [char]
%     Units ...... : (row) units of the data [char]
%
% Output:
%     ylabels : (1xM) cell array of labels, where all but the last are empty unless using SingleLines
%
% Prototype:
%     ylabels = matspace.plotting.private.get_ylabels(2, '', Elements=["x", "y"], SingleLines=true, ...
%         Description='Position', Units='m');
%     assert(isequal(ylabels, {'x [m]', 'y [m]'}));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

arguments
    num_channels (1, 1) double
    y_label  % cellstr or char or string
    kwargs.Elements  (1, :) string  % or cellstr?
    kwargs.SingleLines (1, 1) logical
    kwargs.Description (1, :) char  % or string scalar?
    kwargs.Units (1, :) char  % or string scalar?
end

elements = kwargs.Elements;
single_lines = kwargs.SingleLines;
description = kwargs.Description;
units = kwargs.Units;

if isempty(y_label)
    ylabels = cell(1, num_channels);
    if single_lines
        for i = 1:num_channels
            ylabels{i} = [elements{i},' [',units,']'];
        end
    else
        ylabels(1:end-1) = {''};
        if num_channels > 0
            ylabels{end} = [description,' [',units,']'];
        end
    end
elseif iscell(y_label)
    ylabels = y_label;
else
    ylabels = cell(1, num_channels);
    if single_lines
        ylabels(:) = {y_label};
    else
        ylabels(1:end-1) = {''};
        ylabels{end} = y_label;
    end
end