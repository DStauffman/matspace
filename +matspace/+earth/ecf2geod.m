function [lat, lon, alt] = ecf2geod(x, y, z, kwargs)

% ECF2GEOD  converts earth centered, earth fixed (ECF) coordinates to geodetic latitude, longitude and altitude.
%
% Input:
%     x : (1xN) X component of the position [m]
%         or (3xN) combined position, when it is the only position input [m]
%     y : |opt| (1xN) Y component of the position [m]
%     z : |opt| (1xN) Z component of the position [m]
%     Units : |opt| (char) units for the position and altitude, from {'m', 'ft'}, default is 'm' [char]
%
% Output:
%     lat : (3xN) combined latitude, longitude and altitude, when there is only one output [rad, rad, m]
%         or (1xN) geodetic latitude, when there are three outputs [rad]
%     lon : |opt| (1xN) longitude [rad]
%     alt : |opt| (1xN) altitude above the ellipsoid [m]
%
% Prototype:
%     lla = matspace.earth.ecf2geod([6388137; 0; 0]);
%     assert(all(abs(lla - [0; 0; 10000]) < 1e-6));
%
%     % separate inputs and outputs
%     [lat, lon, alt] = matspace.earth.ecf2geod(0, 6378137, 0);
%     assert(all(abs([lat, lon, alt] - [0, pi/2, 0]) < 1e-6));
%
% See Also:
%     matspace.earth.geod2ecf, matspace.earth.get_earth_shape
%
% Notes:
%     1.  This is a series approximation with one correction step, but it is accurate to better than
%         a micrometer for altitudes from the surface to beyond geosynchronous orbit.
%     2.  It is not meant for positions deep inside the Earth, and returns NaNs at the very center.
%
% References:
%     1.  Olson, D. K., "Converting Earth-Centered, Earth-Fixed Coordinates to Geodetic Coordinates",
%         IEEE Transactions on Aerospace and Electronic Systems, 32 (1996) 473-476.
%
% Change Log:
%     1.  Written by David C. Stauffer in December 2026 based on the "olson" algorithm in the Python version.

arguments (Input)
    x double
    y double = []
    z double = []
    kwargs.Units {mustBeMember(kwargs.Units, ["m", "ft"])} = 'm'
end
arguments (Output)
    lat double
    lon double
    alt double
end

import matspace.earth.get_earth_shape

% split up the combined input
if nargin == 1
    if size(x, 1) ~= 3 || ~ismatrix(x)
        error('matspace:earth:BadSize', 'The combined position must be 3xN.');
    end
    z = x(3, :);
    y = x(2, :);
    x = x(1, :);
elseif nargin == 2
    error('matspace:earth:UnexpectedNargin', 'X, Y and Z must be given together.');
end
if numel(x) ~= numel(y) || numel(x) ~= numel(z)
    error('matspace:earth:BadSize', 'X, Y and Z must be the same size.');
end
x = x(:).';
y = y(:).';
z = z(:).';

% derived parameters
[a, ~, f] = get_earth_shape(kwargs.Units);
e2 = f * (2 - f);
a1 = a * e2;
a2 = a1 * a1;
a3 = a1 * e2 / 2;
a4 = 2.5 * a2;
a5 = a1 + a3;
a6 = 1 - e2;

w  = sqrt(x.^2 + y.^2);
zp = abs(z);
r  = sqrt(w.^2 + z.^2);
s2 = z.^2 ./ r.^2;
c2 = w.^2 ./ r.^2;
u  = a2 ./ r;
v  = a3 - a4 ./ r;

% initial latitude in the northern hemisphere, solving for the sine away from the poles, and for the
% cosine near them.  Any points without a solution stay as NaNs.
s   = nan(size(r));
c   = nan(size(r));
lat = nan(size(r));
is_low = c2 > 0.3;
s(is_low) = (zp(is_low) ./ r(is_low)) .* (1 + c2(is_low) .* (a1 + u(is_low) + ...
    s2(is_low) .* v(is_low)) ./ r(is_low));
ix = is_low & s <= 1;
lat(ix) = asin(s(ix));
c(ix) = sqrt(1 - s(ix).^2);

c(~is_low) = (w(~is_low) ./ r(~is_low)) .* (1 - s2(~is_low) .* (a5 - u(~is_low) - ...
    c2(~is_low) .* v(~is_low)) ./ r(~is_low));
ix = ~is_low & abs(c) <= 1;
lat(ix) = acos(c(ix));
s(ix) = sqrt(1 - c(ix).^2);

% correct the latitude and calculate the altitude
g  = 1 - e2 * s.^2;
rg = a ./ sqrt(g);
rf = a6 * rg;
u  = w - rg .* c;
v  = zp - rf .* s;
f1 = c .* u + s .* v;
m  = c .* v - s .* u;
p  = m ./ (rf ./ g + f1);
lat = lat + p;
lat(z < 0) = -lat(z < 0);
lon = atan2(y, x);
alt = f1 + m .* p / 2;

% combine the output
if nargout <= 1
    lat = [lat; lon; alt];
end