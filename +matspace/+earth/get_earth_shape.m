function [a, b, f] = get_earth_shape(units)

% GET_EARTH_SHAPE  gets the size and shape of the WGS84 ellipsoid that is used to model the Earth.
%
% Input:
%     units : |opt| (char) units for the output, from {'m', 'ft'}, default is 'm' [char]
%
% Output:
%     a : (scalar) semi-major (equatorial) axis [m] or [ft]
%     b : (scalar) semi-minor (polar) axis [m] or [ft]
%     f : (scalar) flattening [ndim]
%
% Prototype:
%     [a, b, f] = matspace.earth.get_earth_shape();
%     assert(a == 6378137);
%     assert(abs(b - 6356752.3142) < 1e-3);
%
% See Also:
%     matspace.earth.geod2ecf, matspace.earth.ecf2geod
%
% Change Log:
%     1.  Written by David C. Stauffer in December 2026 based on constants from the Python version.

arguments (Input)
    units {mustBeMember(units, ["m", "ft"])} = 'm'
end
arguments (Output)
    a (1, 1) double
    b (1, 1) double
    f (1, 1) double
end

a = 6378137;
f = 1 / 298.257223563;
if strcmp(units, 'ft')
    a = a / 0.3048;
end
b = a * (1 - f);