function [mult] = get_time_factor(unit)

% GET_TIME_FACTOR  gets the factor to convert the given time unit to seconds.
%
% Input:
%     unit : (row) unit to get the factor for, from {'epoch', 'sec', 'min', 'hr', 'day'} [char]
%
% Output:
%     mult : (scalar) multiplication factor [num]
%
% Prototype:
%     mult = matspace.plotting.get_time_factor('hr');
%     assert(mult == 3600);
%
% Change Log:
%     1.  Written by David C. Stauffer in June 2020.
%     2.  Ported into Matlab by David C. Stauffer in January 2026.
%     3.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

arguments (Input)
    unit {mustBeMember(unit, ["epoch", "sec", "min", "hr", "day"])}
end
arguments (Output)
    mult (1, 1) double
end

switch unit
    case 'epoch'
        mult = 1/400;
    case 'sec'
        mult = 1;
    case 'min'
        mult = 60;
    case 'hr'
        mult = 3600;
    case 'day'
        mult = 86400;
    otherwise
        error('matspace:plotting:BadTimeUnits', 'Unexpected value for "%s".', unit);
end