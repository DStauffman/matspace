function [ix] = build_indices(times, rms_xmin, rms_xmax, kwargs)

% Builds a structure of indices for the given RMS (or mean) start and stop times.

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