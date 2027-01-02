function [times, datum]  = make_time_and_data_lists(time, data, kwargs)

% MAKE_TIME_AND_DATA_LISTS  turns the different types of inputs into cell arrays with one entry per channel.
%
% Input:
%     time ..... : (1xN) time points, or cell array of them [num or datetime]
%     data ..... : (MxN) data points, or cell array of them [num]
%     DataAsRows : (scalar) true/false flag for one row (or one column) per channel [bool]
%     IsQuat ... : |opt| (scalar) true/false flag to check that the data is a normalized quaternion, default is false [bool]
%
% Output:
%     times : (1xM) cell array of times for each channel
%     datum : (1xM) cell array of data for each channel
%
% Prototype:
%     [times, datum] = matspace.plotting.private.make_time_and_data_lists(0:10, rand(2, 11), DataAsRows=true);
%     assert(isequal(times, {0:10, 0:10}));
%     assert(length(datum) == 2);
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.
%     2.  Updated by David C. Stauffer in December 2026 to fix the quaternion option.

arguments
    time
    data
    kwargs.DataAsRows (1, 1) logical
    kwargs.IsQuat (1, 1) logical = false
end

import matspace.quaternions.mustBeQuat

data_as_rows = kwargs.DataAsRows;
is_quat = kwargs.IsQuat;

if isempty(data)
    % assert isempty(time, 'Time must be empty if data is empty.'  % TODO: include this?
    times = cell(1, 0);
    datum = cell(1, 0);
    return
end
if iscell(data)
    datum = data;
else
    this_data = data;
    if ~ismatrix(this_data)
        error('matspace:plotting:BadDataSize', 'data_one must be 0d, 1d or 2d.');
    end
    if data_as_rows
        datum = cell(1, size(this_data, 1));
        for i = 1:size(this_data, 1)
            datum{i} = this_data(i, :);
        end
    else
        datum = cell(1, size(this_data, 2));
        for i = 1:size(this_data, 2)
            datum{i} = this_data(:, i);
        end
    end
end
num_chan = length(datum);
if is_quat && num_chan ~= 4
    error('matspace:BadQuat', 'Must be a 4-element quaternion');
end
if is_quat
    if ~isscalar(unique(cellfun(@numel, datum)))
        error('matspace:BadQuat', 'All four quaternion components must have the same length.');
    end
    % allow for missing data and single precision, as this is only for plotting
    all_quats = cell2mat(cellfun(@(x) reshape(x, [], 1), datum, UniformOutput=false)).';
    mustBeQuat(all_quats, Precision=1e-6, AllowNans=true);
end
if iscell(time)
    if length(time) ~= num_chan
        error('matspace:plotting:SizeMismatch', 'The number of time channels must match the number of data channels, not %i and %i.', length(time), num_chan);
    end
    times = time;
else
    [times(1:num_chan)] = {time};
end