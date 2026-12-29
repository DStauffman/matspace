function [new_units, unit_conv, leg_units, leg_conv] = get_units(units, second_units, legend_scale)

% GET_UNITS  gets the unit conversions for the second Y axis and the legend.
%
% Input:
%     units ...... : (row) units of the data [char]
%     second_units : prefix, scale factor or {label, factor} for a second Y axis [char, num or cell]
%     legend_scale : prefix, scale factor or {label, factor} for the legend, if empty, then use second_units [char, num or cell]
%
% Output:
%     new_units : (row) units for the second Y axis [char]
%     unit_conv : (scalar) scale factor for the second Y axis [num]
%     leg_units : (row) units for the legend [char]
%     leg_conv  : (scalar) scale factor for the legend [num]
%
% Prototype:
%     [new_units, unit_conv, leg_units, leg_conv] = matspace.plotting.private.get_units('m', 'milli', 'unity');
%     assert(strcmp(new_units, 'mm'));
%     assert(unit_conv == 1000);
%     assert(strcmp(leg_units, 'm'));
%     assert(leg_conv == 1);
%
% See Also:
%     matspace.plotting.get_unit_conversion
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.
%     2.  Updated by David C. Stauffer in December 2026 to allow strings.

arguments (Output)
    new_units (1, :) char
    unit_conv (1, 1) double
    leg_units (1, :) char
    leg_conv (1, 1) double
end

import matspace.plotting.get_unit_conversion

if isstring(legend_scale)
    legend_scale = char(legend_scale);  % so that "" is treated as empty
end
[new_units, unit_conv] = get_unit_conversion(second_units, units);
if ~isempty(legend_scale)
    [leg_units, leg_conv] = get_unit_conversion(legend_scale, units);
else
    leg_units = new_units;
    leg_conv = unit_conv;
end