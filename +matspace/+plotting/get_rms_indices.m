function [ix] = get_rms_indices(time_one, time_two, time_overlap, kwargs)

% GET_RMS_INDICES  gets the indices and time points for doing RMS calculations and plotting RMS lines.
%
% Input:
%     time_one ... : (1xA) time points for the first data set [num or datetime]
%     time_two ... : (1xB) time points for the second data set [num or datetime]
%     time_overlap : (1xC) time points that are in both data sets [num or datetime]
%     XMin ....... : |opt| (scalar) minimum time to include in the calculation, default is -inf [num or datetime]
%     XMax ....... : |opt| (scalar) maximum time to include in the calculation, default is inf [num or datetime]
%
% Output:
%     ix : (struct) times and indices, with fields:
%         .pts ... : (1x2) times to start and end the RMS calculations [num or datetime]
%         .one ... : (1xA) flags for the points in time_one within the bounds [bool]
%         .two ... : (1xB) flags for the points in time_two within the bounds [bool]
%         .overlap : (1xC) flags for the points in time_overlap within the bounds [bool]
%
% Prototype:
%     time_one     = 0:10;
%     time_two     = 2:12;
%     time_overlap = 2:10;
%     xmin         = 1;
%     xmax         = 8;
%     ix = matspace.plotting.get_rms_indices(time_one, time_two, time_overlap, xmin=xmin, xmax=xmax);
%     assert(all(ix.pts == [1 8]));
%
% Change Log:
%     1.  Written by David C. Stauffer in May 2020 when it needed to handle datetime64 objects.
%     2.  Translated into Matlab by David C. Stauffer in January 2026.
%     3.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

arguments
    time_one (1, :) {mustBeDoubleOrDatetime} = zeros(1, 0)
    time_two (1, :) {mustBeDoubleOrDatetime} = zeros(1, 0)
    time_overlap (1, :) {mustBeDoubleOrDatetime} = zeros(1, 0)
    kwargs.XMin (1, 1) {mustBeDoubleOrDatetime} = -inf
    kwargs.XMax (1, 1) {mustBeDoubleOrDatetime} = inf
end

% process inputs
xmin = kwargs.XMin;
xmax = kwargs.XMax;

% check consistency of inputs (if any are datetimes, then any non-empty must be datetime)
valid_nums = true(1, 5);
valid_date = true(1, 5);
if ~isempty(time_one)
    valid_nums(1) = isnumeric(time_one);
    valid_date(1) = isdatetime(time_one);
end
if ~isempty(time_two)
    valid_nums(2) = isnumeric(time_two);
    valid_date(2) = isdatetime(time_two);
end
if ~isempty(time_overlap)
    valid_nums(3) = isnumeric(time_overlap);
    valid_date(3) = isdatetime(time_overlap);
end
valid_nums(4) = isnumeric(xmin) || isnat(xmin);
valid_date(4) = isdatetime(xmin) || isinf(xmin);
valid_nums(5) = isnumeric(xmax) || isnat(xmax);
valid_date(5) = isdatetime(xmax) || isinf(xmax);

% initialize output
ix = struct();
if all(valid_nums)
    ix.pts = zeros(1, 0);
elseif all(valid_date)
    time_zones = strings(1, 0);
    if ~isempty(time_one)
        time_zones(end + 1) = string(time_one.TimeZone);
    end
    if ~isempty(time_two)
        time_zones(end + 1) = string(time_two.TimeZone);
    end
    if ~isempty(time_overlap)
        time_zones(end + 1) = string(time_overlap.TimeZone);
    end
    if isfinite(xmin)
        time_zones(end + 1) = string(xmin.TimeZone);
    end
    if isfinite(xmax)
        time_zones(end + 1) = string(xmax.TimeZone);
    end
    time_zone = unique(time_zones);
    if ~isscalar(time_zone)
        error('matspace:plotting:TimeZoneMismatch', 'All times must be in the same time zone.');
    end
    ix.pts = NaT(1, 0, TimeZone=time_zone(1));
else
    error('matspace:plotting:MixedTimeTypes', 'All inputs must be numeric or datetime, but you cannot mix and match');
end
ix.one = false(1, 0);
ix.two = false(1, 0);
ix.overlap = false(1, 0);

% alias some flags
have1 = ~isempty(time_one);
have2 = ~isempty(time_two);
have3 = ~isempty(time_overlap);
% get the min/max times
if have1
    if have2
        % have both
        t_min = min([min(time_one), min(time_two)]);
        t_max = max([max(time_one), max(time_two)]);
    else
        % have only time 1
        t_min = min(time_one);
        t_max = max(time_one);
    end
elseif have2
    % have only time 2
    t_min = min(time_two);
    t_max = max(time_two);
else
    % have neither time 1 nor time 2
    error('matspace:plotting:NoData', 'At least one time vector must be given.');
end
if process(xmin, t_max, @lt)
    if have1
        p1_min = time_one >= xmin;
    end
    if have2
        p2_min = time_two >= xmin;
    end
    if have3
        p3_min = time_overlap >= xmin;
    end
    ix.pts = [ix.pts, max([xmin, t_min])];
else
    if have1
        p1_min = true(size(time_one));
    end
    if have2
        p2_min = true(size(time_two));
    end
    if have3
        p3_min = true(size(time_overlap));
    end
    ix.pts = [ix.pts, t_min];
end
if process(xmax, t_min, @gt)
    if have1
        p1_max = time_one <= xmax;
    end
    if have2
        p2_max = time_two <= xmax;
    end
    if have3
        p3_max = time_overlap <= xmax;
    end
    ix.pts = [ix.pts, min([xmax, t_max])];
else
    if have1
        p1_max = true(size(time_one));
    end
    if have2
        p2_max = true(size(time_two));
    end
    if have3
        p3_max = true(size(time_overlap));
    end
    ix.pts = [ix.pts, t_max];
end
if ~(length(ix.pts) == 2 && ix.pts(1) <= ix.pts(2))
    pts_text = join(fillmissing(string(ix.pts), 'constant', "NaN"), ', ');
    error('matspace:plotting:BadTimeLimits', 'Time points aren''t as expected: "%s"', pts_text);
end
% calculate indices
if have1
    ix.one = p1_min & p1_max;
end
if have2
    ix.two = p2_min & p2_max;
end
if have3
    ix.overlap = p3_min & p3_max;
end


%% Subfunctions - process
function [process] = process(time, t_bound, func)
% Determines if the given time should be processed.
if isdatetime(time)
    process = ~isnat(time) && func(time, t_bound);
elseif isempty(time)
    process = false;
else
    process = ~isnan(time) && ~isinf(time) && func(time, t_bound);
end


%% Subfunctions - mustBeDoubleOrDatetime
function [] = mustBeDoubleOrDatetime(x)

if ~isnumeric(x) && ~isdatetime(x)
    throwAsCaller(MException('matspace:plotting:BadTimeValue', 'Input must be numeric or datetime.'))
end