function [quat] = quat_from_axis_angle(axis, angle)

% QUAT_FROM_AXIS_ANGLE  constructs quaternion(s) expressing the given rotation(s) about the given axes.
%
% Input:
%     axis  : (3xN) or (3x1) unit vector(s) for the axis of rotation [ndim]
%     angle : (1xN) or (scalar) angle(s) of rotation [rad]
%
% Output:
%     quat  : (4xN) quaternion(s) representing the given rotation(s) [ndim]
%
% Prototype:
%     axis  = sqrt([9/50; 16/50; 0.5]);
%     angle = 5/180*pi;
%     quat  = matspace.quaternions.quat_from_axis_angle(axis, angle);
%     assert(all(abs(quat - [0.01850614; 0.02467485; 0.03084356; 0.99904822]) < 1e-8));
%
% See Also:
%     matspace.quaternions.qrot, matspace.quaternions.quat_from_rotation_vector,
%     matspace.quaternions.quat_from_euler
%
% Notes:
%     1.  A single axis can be used with multiple angles, or a single angle with multiple axes.
%     2.  An axis of all zeros gives the identity quaternion, regardless of the angle.
%     3.  The scalar component of the output is never negative.
%
% Reference:
%     A quaternion is given by [x*s; y*s; z*s; c] where c = cos(theta/2) and s = sin(theta/2)
%     See: https://en.wikipedia.org/wiki/Quaternions_and_spatial_rotation
%
% Change Log:
%     1.  Written by David C. Stauffer in April 2021.
%     2.  Translated into Matlab from the dstauffman Python library in December 2026.

arguments (Input)
    axis (3, :) double
    angle (1, :) double
end
arguments (Output)
    quat (4, :) double
end

% check that the sizes are compatible
if size(axis, 2) ~= 1 && ~isscalar(angle) && size(axis, 2) ~= length(angle)
    error('matspace:quaternions:SizeMismatch', ...
        'The number of axes (%i) and angles (%i) must match, unless one of them is a single value.', ...
        size(axis, 2), length(angle));
end

% scale the unit vector(s) by the sine term
xyz = axis .* sin(angle / 2);

% calculate the cosine term, expanding a single angle to cover multiple axes
c = cos(angle / 2) + zeros(1, size(xyz, 2));

% use the identity quaternion for any null rotations
c(all(xyz == 0, 1)) = 1;

% combine and enforce positive sign on scalar component
quat = [xyz; c];
quat(:, c < 0) = -quat(:, c < 0);
