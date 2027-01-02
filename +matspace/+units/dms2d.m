function [out] = dms2d(in)

% DMS2D  converts an angle from degrees, minutes and seconds to degrees.
%
% Inputs:
%     in : 3xN array of angles with rows:
%         row 1 : whole degree part of angle(s)
%         row 2 : whole minute part of angle(s)
%         row 3 : fractional second part of angle(s)
%
% Outputs
%     out : scalar or row vector of angles in degrees
%
% Prototype:
%     dms = matspace.units.dms2d([3; 15; 45]);
%     assert(dms == 3 + 0.25 + 0.0125);
%
% Notes:
%     1.  The sign is only on the degrees, and it applies to the whole angle, so [-38; 27; 15] is
%         -(38 + 27/60 + 15/3600). Angles between -1 and 0 have negative zero degrees, as in [-0; 15; 0].
%
% Change Log:
%     1.  Written by David C. Stauffer for AA279 on 12 May 2007.
%     2.  Moved to utils/units in Feb 2009
%     3.  Incorporated into matspace library in Nov 2016.
%     4.  Updated by David C. Stauffer in April 2020 to put into a package.
%     5.  Updated in December 2026 to use the standard convention for negative angles, by applying the sign to all the parts.

arguments
    in (3, :) double
end

% find the sign, including for negative zero
s = ones(1, size(in, 2));
s(in(1, :) < 0 | 1./in(1, :) == -inf) = -1;

% find fractional degrees by adding parts together
out = in(1, :) + s.*in(2, :)/60 + s.*in(3, :)/3600;