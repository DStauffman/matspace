function [quat] = quat_from_rotation_vector(rv)

% QUAT_FROM_ROTATION_VECTOR  constructs quaternion(s) expressing the given rotation vector(s).
%
% Input:
%     rv   : (3xN) rotation vector(s), where the magnitude is the amount of rotation [rad]
%
% Output:
%     quat : (4xN) quaternion(s) representing the given rotation(s) [ndim]
%
% Prototype:
%     rv   = 5/180*pi * sqrt([9/50; 16/50; 0.5]);
%     quat = matspace.quaternions.quat_from_rotation_vector(rv);
%     assert(all(abs(quat - [0.01850614; 0.02467485; 0.03084356; 0.99904822]) < 1e-8));
%
% See Also:
%     matspace.quaternions.quat_from_axis_angle, matspace.quaternions.quat_from_euler
%
% Notes:
%     1.  A rotation vector of all zeros gives the identity quaternion.
%
% Change Log:
%     1.  Written by David C. Stauffer in June 2024.
%     2.  Translated into Matlab from the dstauffman Python library in December 2026.

arguments (Input)
    rv (3, :) double
end
arguments (Output)
    quat (4, :) double
end

% Imports
import matspace.quaternions.quat_from_axis_angle

% split into magnitude and direction, while avoiding a divide by zero for null rotations
angle = realsqrt(sum(rv .^ 2, 1));
scale = angle;
scale(scale == 0) = 1;
quat = quat_from_axis_angle(rv ./ scale, angle);
