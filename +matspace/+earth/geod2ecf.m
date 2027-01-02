function [x, y, z] = geod2ecf(lat, lon, alt, kwargs)

% GEOD2ECF  converts geodetic latitude, longitude and altitude to earth centered, earth fixed (ECF) coordinates.
%
% Summary:
%     The X axis of the ECF frame goes through the prime meridian, the Z axis goes through the north
%     pole, and the Y axis completes a right handed coordinate system.
%
% Input:
%     lat : (1xN) geodetic latitude [rad]
%         or (3xN) combined latitude, longitude and altitude, when it is the only position input
%     lon : |opt| (1xN) longitude [rad]
%     alt : |opt| (1xN) altitude above the ellipsoid [m]
%     Units : |opt| (char) units for the altitude and the output, from {'m', 'ft'}, default is 'm' [char]
%
% Output:
%     x : (3xN) position, when there is only one output [m]
%         or (1xN) X component of the position, when there are three outputs [m]
%     y : |opt| (1xN) Y component of the position [m]
%     z : |opt| (1xN) Z component of the position [m]
%
% Prototype:
%     xyz = matspace.earth.geod2ecf([pi/2; 0; 0]);
%     assert(all(abs(xyz - [0; 0; 6356752.3142]) < 1e-3));
%
%     % separate inputs and outputs
%     [x, y, z] = matspace.earth.geod2ecf(0, pi/2, 1000);
%     assert(all(abs([x, y, z] - [0, 6379137, 0]) < 1e-3));
%
% See Also:
%     matspace.earth.ecf2geod, matspace.earth.get_earth_shape
%
% Change Log:
%     1.  Written by David C. Stauffer in December 2026 based on the Python version from July 2021.

arguments (Input)
    lat double
    lon double = []
    alt double = []
    kwargs.Units {mustBeMember(kwargs.Units, ["m", "ft"])} = 'm'
end
arguments (Output)
    x double
    y double
    z double
end

import matspace.earth.get_earth_shape

% split up the combined input
if nargin == 1
    if size(lat, 1) ~= 3 || ~ismatrix(lat)
        error('matspace:earth:BadSize', 'The combined latitude, longitude and altitude must be 3xN.');
    end
    alt = lat(3, :);
    lon = lat(2, :);
    lat = lat(1, :);
elseif nargin == 2
    error('matspace:earth:UnexpectedNargin', 'Latitude, longitude and altitude must be given together.');
end
lat = lat(:).';
lon = lon(:).';
alt = alt(:).';

[a, b] = get_earth_shape(kwargs.Units);

% radius of curvature in the prime vertical
rn = a^2 ./ sqrt(a^2 * cos(lat).^2 + b^2 * sin(lat).^2);

% calculate the position
x = (rn + alt) .* cos(lat) .* cos(lon);
y = (rn + alt) .* cos(lat) .* sin(lon);
z = ((b/a)^2 * rn + alt) .* sin(lat) .* ones(size(lon));

% combine the output
if nargout <= 1
    x = [x; y; z];
end