function [earth_vec] = find_earth_intersect(position, pointing, kwargs)

% FIND_EARTH_INTERSECT  finds where a line of sight intersects the surface of the Earth.
%
% Input:
%     position : (3xN or 3x1) position to look from, in earth centered, earth fixed coordinates [m]
%     pointing : (3xN or 3x1) unit vector for the direction to look, in the same frame as the position [ndim]
%     Units : |opt| (char) units for the position and the output, from {'m', 'ft'}, default is 'm' [char]
%     UseBackside : |opt| (scalar) true/false flag to return the point where the line exits the far
%         side of the Earth instead of where it enters, default is false [bool]
%
% Output:
%     earth_vec : (3xN) location on the surface of the Earth, or NaNs if it isn't in the direction
%         being looked at [m]
%
% Prototype:
%     earth_vec = matspace.earth.find_earth_intersect([1e7; 0; 0], [-1; 0; 0]);
%     assert(all(abs(earth_vec - [6378137; 0; 0]) < 1e-6));
%
%     % looking directly away from the Earth
%     earth_vec = matspace.earth.find_earth_intersect([1e7; 0; 0], [1; 0; 0]);
%     assert(all(isnan(earth_vec)));
%
% See Also:
%     matspace.earth.find_earth_intersect_wrapper, matspace.earth.ecf2geod
%
% Notes:
%     1.  The Earth is the WGS84 ellipsoid.  It is symmetric about the Z axis, so inertial coordinates
%         also work if their Z axis is aligned with the one for the Earth.
%     2.  When inside the Earth, the point where the line enters is always behind the position, so
%         only UseBackside=true will find an intersection.
%
% Change Log:
%     1.  Written by David C. Stauffer in December 2026 based on the Python version.

arguments (Input)
    position (3, :) double
    pointing (3, :) double
    kwargs.Units {mustBeMember(kwargs.Units, ["m", "ft"])} = 'm'
    kwargs.UseBackside (1, 1) logical = false
end
arguments (Output)
    earth_vec (3, :) double
end

import matspace.earth.get_earth_shape

[a, b] = get_earth_shape(kwargs.Units);

px = position(1, :);
py = position(2, :);
pz = position(3, :);
ux = pointing(1, :);
uy = pointing(2, :);
uz = pointing(3, :);

% solve this quadratic equation for the distance d:
%     (px + d*ux)^2/a^2 + (py + d*uy)^2/a^2 + (pz + d*uz)^2/b^2 = 1
component = -a^2 * pz.*uz - b^2 * (px.*ux + py.*uy);
radical   = a^4 * uz.^2 + a^2 * b^2 * (ux.^2 + uy.^2) - a^2 * ((px.*uz - pz.*ux).^2 + ...
    (py.*uz - pz.*uy).^2) - b^2 * (px.*uy - py.*ux).^2;
magnitude = a^2 * uz.^2 + b^2 * (ux.^2 + uy.^2);

% the line misses the Earth when there isn't a real solution
radical(radical < 0) = nan;
if kwargs.UseBackside
    d = (component + b * sqrt(radical)) ./ magnitude;
else
    d = (component - b * sqrt(radical)) ./ magnitude;
end

% ignore intersections that are behind the position, with a small tolerance for positions already on the surface
d(d < -1e-9 * a) = nan;
earth_vec = position + d .* pointing;