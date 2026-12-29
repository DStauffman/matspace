function [lat, lon, alt] = find_earth_intersect_wrapper(position_eci, q_body_eci, vec_body, q_eci2ecf, kwargs)

% FIND_EARTH_INTERSECT_WRAPPER  finds the latitude and longitude where a body vector intersects the Earth.
%
% Input:
%     position_eci : (3xN or 3x1) position to look from, in earth centered inertial coordinates [m]
%     q_body_eci   : (4xN or 4x1) quaternion that rotates vectors from the body to the inertial frame [ndim]
%     vec_body     : (3xN or 3x1) unit vector for the direction to look, in the body frame [ndim]
%     q_eci2ecf    : (4xN or 4x1) quaternion that rotates vectors from the inertial to the earth fixed frame [ndim]
%     Units ...... : |opt| (char) units for the position and altitude, from {'m', 'ft'}, default is 'm' [char]
%     UseBackside  : |opt| (scalar) true/false flag to return the point where the line exits the far
%         side of the Earth instead of where it enters, default is false [bool]
%
% Output:
%     lat : (3xN) combined latitude, longitude and altitude, when there is only one output [rad, rad, m]
%         or (1xN) geodetic latitude, when there are three outputs [rad]
%     lon : |opt| (1xN) longitude [rad]
%     alt : |opt| (1xN) altitude, which is zero other than numerical error [m]
%
% Prototype:
%     position_eci = [1e7; 1e7; 1e7];
%     q_body_eci = [0; 0; 0; 1];
%     vec_body = [-0.7274; -0.3637; -0.5819];
%     q_eci2ecf = [0; 0; 0; 1];
%     lla = matspace.earth.find_earth_intersect_wrapper(position_eci, q_body_eci, vec_body, q_eci2ecf);
%     assert(all(abs(rad2deg(lla(1:2)) - [27.2269; 78.5624]) < 1e-4));
%
% See Also:
%     matspace.earth.find_earth_intersect, matspace.earth.ecf2geod, matspace.quaternions.quat_times_vector
%
% Notes:
%     1.  All the outputs are NaNs when the Earth isn't in the direction being looked at.
%
% Change Log:
%     1.  Written by David C. Stauffer in December 2026 based on the Python version.

arguments (Input)
    position_eci (3, :) double
    q_body_eci (4, :) double
    vec_body (3, :) double
    q_eci2ecf (4, :) double
    kwargs.Units {mustBeMember(kwargs.Units, ["m", "ft"])} = 'm'
    kwargs.UseBackside (1, 1) logical = false
end
arguments (Output)
    lat double
    lon double
    alt double
end

import matspace.earth.ecf2geod
import matspace.earth.find_earth_intersect
import matspace.quaternions.quat_times_vector

% rotate everything into the earth fixed frame
pointing_eci = quat_times_vector(q_body_eci, vec_body);
position_ecf = quat_times_vector(q_eci2ecf, position_eci);
pointing_ecf = quat_times_vector(q_eci2ecf, pointing_eci);

% find the intersection and convert it
earth_ecf = find_earth_intersect(position_ecf, pointing_ecf, Units=kwargs.Units, UseBackside=kwargs.UseBackside);
[lat, lon, alt] = ecf2geod(earth_ecf, Units=kwargs.Units);

% combine the output
if nargout <= 1
    lat = [lat; lon; alt];
end