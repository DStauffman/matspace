function [out] = d2dms(in)

% D2DMS  converts an angle from degrees to degrees, minutes and seconds.
%
% Inputs:
%     in : scalar or row vector of angles in degrees
%
% Outputs
%     out : 3xN array of angles with rows:
%         row 1 : whole degree part of angle(s)
%         row 2 : whole minute part of angle(s)
%         row 3 : fractional second part of angle(s)
%
% Prototype:
%     dms = matspace.units.d2dms(38.45);
%     assert(all(abs(dms - [38; 27; 0]) < 1e-10));
%
% Notes:
%     1.  The sign is only on the degrees, and it applies to the whole angle, so [-38; 27; 15] is
%         -(38 + 27/60 + 15/3600). Angles between -1 and 0 have negative zero degrees, as in [-0; 15; 0].
%
% Change Log:
%     1.  Written by David C. Stauffer for AA279 on 29 Apr 2007.
%     2.  Moved to utils/units in Feb 2009.
%     3.  Incorporated into matspace library in Nov 2016.
%     4.  Updated by David C. Stauffer in April 2020 to put into a package.
%     5.  Updated in December 2026 to use the standard convention for negative angles, instead of rounding down.

arguments
    in (1, :) double {mustBeVector}
end

% calculate size of array
n = size(in, 2);

% initialize output
out = zeros(3, n);

% split off the sign
s = ones(1, n);
s(in < 0) = -1;
x = abs(in);

% find whole degrees, including the sign (which gives negative zero for angles between -1 and 0)
out(1, :) = s .* floor(x);
% find whole minutes
out(2, :) = floor(mod(x, 1)*60);
% find fractional seconds
out(3, :) = (mod(x, 1) - out(2, :)/60) * 3600;