function [data_func, func_name] = calc_rms(datum, ix, kwargs)

% CALC_RMS  calculates the RMS or mean of each channel, ignoring any NaNs.
%
% Input:
%     datum . : (1xM) cell array of data for each channel
%     ix .... : (1xM) cell array of flags or indices for the points to use
%     UseMean : (scalar) true/false flag to use the mean instead of the RMS [bool]
%
% Output:
%     data_func : (1xM) cell array of the results for each channel
%     func_name : (row) name of the calculation, 'RMS' or 'Mean' [char]
%
% Prototype:
%     [data_func, func_name] = matspace.plotting.private.calc_rms({[1 1 1], [3 4 5]}, {1:3, 1:2}, UseMean=true);
%     assert(isequal(data_func, {1, 3.5}));
%     assert(strcmp(func_name, 'Mean'));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

arguments
    datum (1, :) cell
    ix (1, :) cell
    kwargs.UseMean (1, 1) logical
end

use_mean = kwargs.UseMean;

if ~use_mean
    func_name = 'RMS';
    func_lamb = @(x) rms(x, 'omitnan');
else
    func_name = 'Mean';
    func_lamb = @(x) mean(x, 'omitnan');
end
data_func = cell(1, length(datum));
for j = 1:length(datum)
    data = datum{j};
    data_func{j} = func_lamb(data(ix{j}));
end