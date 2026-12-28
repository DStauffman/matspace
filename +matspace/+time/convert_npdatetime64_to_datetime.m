function [out] = convert_npdatetime64_to_datetime(np_date, kwargs)

% CONVERT_NPDATETIME64_TO_DATETIME  converts a given numpy datetime64 to a Matlab datetime.
%
% Input:
%     np_date      : numpy datetime to convert to matlab datetime
%     kwargs       :
%         Units    : numpy datetime64 units, default is 'ns'
%         TimeZone : time zone, default is UTC
%
% Output:
%     out : date as matlab datetime
%
% Prototype:
%     np_date = 1770234209000000000;
%     out = matspace.time.convert_npdatetime64_to_datetime(np_date);
%     assert(out == datetime(2026, 2, 4, 19, 43, 29, TimeZone='UTC'));
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2026.
%     2.  Updated by David C. Stauffer in December 2026 to fix the units that are larger than seconds or smaller than nanoseconds.

arguments (Input)
    np_date {mustBeVector}  % double or int64
    kwargs.Units (1, 1) string = "ns"
    kwargs.TimeZone (1, 1) string = "UTC"
end
arguments (Output)
    out datetime {mustBeVector}
end
units = kwargs.Units;
time_zone = kwargs.TimeZone;

% datetime needs an integer number of ticks per second (up to 2^32), so scale any larger or smaller units
ticks = 1;  % ticks per second
scale = 1;  % seconds per unit, for the larger units
split = 1;  % units per nanosecond, for the smaller units
switch units
    case {'Y', 'M'}
        error('matspace:time:NotImplemented', 'Units of "%s" are not yet implemented.', units);  % TODO: non-linear conversion
    case 'W'
        scale = 7*86400;
    case 'D'
        scale = 86400;
    case 'h'
        scale = 3600;
    case 'm'
        scale = 60;
    case 's'
        ticks = 1;
    case 'ms'
        ticks = 1e3;
    case {'us', 'μs'}
        ticks = 1e6;
    case 'ns'
        ticks = 1e9;
    case 'ps'
        ticks = 1e9;
        split = 1e3;
    case 'fs'
        ticks = 1e9;
        split = 1e6;
    case {'as', 'at'}
        ticks = 1e9;
        split = 1e9;
    otherwise
        error('matspace:time:BadUnits', 'Unexpected units of "%s".', units);
end

if scale ~= 1
    np_date = np_date * scale;
elseif split ~= 1
    % drop anything less than a nanosecond
    if isinteger(np_date)
        np_date = idivide(int64(np_date), int64(split), 'floor');
    else
        np_date = floor(np_date / split);
    end
end
out = datetime(np_date, ConvertFrom='epochtime', Epoch='1970-01-01', TicksPerSecond=ticks, TimeZone=time_zone);