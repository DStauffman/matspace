function [out] = convert_datetime_to_npdatetime64(date_time, kwargs)

% CONVERT_DATETIME_TO_NPDATETIME64  converts a given Matlab datetime to a numpy datetime64.
%
% Input:
%     date_time : (1xN) dates to convert [datetime]
%     Units ... : |opt| (scalar) numpy datetime64 units, default is 'ns' [string]
%
% Output:
%     out : (1xN) numpy datetime64 values, as the number of units since 1970 [int64]
%
% Prototype:
%     date_time = datetime(2026, 2, 4, 19, 43, 29, TimeZone='UTC');
%     out = matspace.time.convert_datetime_to_npdatetime64(date_time);
%     assert(out == int64(1770234209000000000));
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2026.
%     2.  Updated by David C. Stauffer in December 2026 to fix the units that are larger than seconds or smaller than nanoseconds.

arguments (Input)
    date_time {mustBeVector}  % double or int64
    kwargs.Units (1, 1) string = "ns"
end
arguments (Output)
    out {mustBeVector, mustBeNumeric}
end
units = kwargs.Units;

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
    % count the number of whole units, as convertTo would round to the nearest second
    date_time = dateshift(date_time, 'start', 'second');
end
out = convertTo(date_time, 'epochtime', Epoch='1970-01-01', TicksPerSecond=ticks);
if scale ~= 1
    out = idivide(out, int64(scale), 'floor');
elseif split ~= 1
    if any(abs(double(out)) >= double(intmax('int64')) / split)
        error('matspace:time:Overflow', 'The dates are too far from 1970 to be represented in units of "%s".', units);
    end
    out = out * split;
end