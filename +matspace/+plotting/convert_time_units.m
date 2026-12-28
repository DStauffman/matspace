function [new_time] = convert_time_units(time, old_unit, new_unit)

% CONVERT_TIME_UNITS  converts the given time from the old units to the new units.
%
% Input:
%     time ... : (scalar) time in the old units [num]
%     old_unit : (row) name of the old units, from {'epoch', 'sec', 'min', 'hr', 'day'} [char]
%     new_unit : (row) name of the new units, from the same list [char]
%
% Output:
%     new_time : (scalar) time in the new units [num]
%
% Prototype:
%     time = 7200;
%     old_unit = 'sec';
%     new_unit = 'hr';
%     new_time = matspace.plotting.convert_time_units(time, old_unit, new_unit);
%     assert(new_time == 2);
%
% Change Log:
%     1.  Written by David C. Stauffer in June 2020.

arguments (Input)
    time (1, 1) double
    old_unit {mustBeTextScalar}
    new_unit {mustBeTextScalar}
end
arguments (Output)
    new_time (1, 1) double
end

import matspace.plotting.get_time_factor

if strcmp(old_unit, new_unit)
    new_time = time;
    return
end
mult_old = get_time_factor(old_unit);
mult_new = get_time_factor(new_unit);
mult = mult_old / mult_new;
new_time = time * mult;