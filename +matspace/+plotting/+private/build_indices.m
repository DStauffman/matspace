function [ix] = build_indices(times, rms_xmin, rms_xmax, kwargs)

% BUILD_INDICES  builds a structure of indices for RMS (or mean) calculations on one data set.
%
% Input:
%     times .. : (1xM) cell array of times for each channel
%     rms_xmin : (scalar) time to start the RMS calculations [num or datetime]
%     rms_xmax : (scalar) time to end the RMS calculations [num or datetime]
%     Label .. : |opt| (row) name of the field for the flags, from {'one', 'two'}, default is 'one' [char]
%
% Output:
%     ix : (struct) time limits (pts), and a cell array of flags for the points to use for each channel (one or two)
%
% Prototype:
%     ix = matspace.plotting.private.build_indices({0:10}, 1, 8);
%     assert(isequal(ix.pts, [1 8]));
%     assert(nnz(ix.one{1}) == 8);
%
% See Also:
%     matspace.plotting.get_rms_indices, matspace.plotting.private.build_diff_indices
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

arguments
    times
    rms_xmin
    rms_xmax
    kwargs.Label {mustBeMember(kwargs.Label, ["one", "two"])} = 'one'
end
label = kwargs.Label;

import matspace.plotting.get_rms_indices

ix = struct();
ix.pts = zeros(1, 0);
ix.(label) = cell(1, 0);
if isempty(times)
    % no times given, so nothing to calculate
    return
end
if all(cellfun(@(x) isequal(x, times{1}), times)) && ~isempty(times{1})
    % case where all the time vectors are exactly the same
    temp_ix = get_rms_indices(times{1}, xmin=rms_xmin, xmax=rms_xmax);
    ix.pts = temp_ix.pts;
    ix.(label) = repmat({temp_ix.one}, 1, length(times));
    return
end
for i = 1:length(times)
    % general case
    this_time = times{i};
    if isempty(this_time)
        % keep a place for this channel, but it can't contribute to the start and stop times
        ix.(label){end + 1} = false(1, 0);
        continue
    end
    temp_ix = get_rms_indices(this_time, xmin=rms_xmin, xmax=rms_xmax);
    if isempty(ix.pts)
        ix.pts = temp_ix.pts;
    else
        ix.pts = [min([ix.pts(1), temp_ix.pts(1)]), max([ix.pts(2), temp_ix.pts(2)])];
    end
    ix.(label){end + 1} = temp_ix.one;
end