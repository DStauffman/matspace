function [rates] = convert_att_quat_to_body_rate(time, quat, kwargs)

% CONVERT_ATT_QUAT_TO_BODY_RATE  converts a time history of attitude quaternions into the equivalent
%     body rates that would produce them.
%
% Input:
%     time ..... : (1xN) time vector, as numeric seconds, datetimes or durations [sec]
%     quat ..... : (4xN) attitude quaternion history [ndim]
%     KeyWords . :
%         Append : (scalar) true/false flag for whether to repeat the final rate to keep the length
%             unchanged, default is true [bool]
%
% Output:
%     rates .... : (3xN) body rate history, or (3xN-1) if not appending [rad/sec]
%
% Prototype:
%     time  = [0, 0.1, 0.2];
%     quat  = matspace.quaternions.qrot(1, [0, 0.01, 0.02]);
%     rates = matspace.quaternions.convert_att_quat_to_body_rate(time, quat);
%     assert(all(abs(rates - [0.1; 0; 0]) < 1e-12, 'all'));
%
% See Also:
%     matspace.quaternions.quat_angle_diff, matspace.quaternions.quat_prop
%
% Notes:
%     1.  Each rate is the average over the interval from that time to the next one.
%
% Change Log:
%     1.  Translated into Matlab from the dstauffman Python library in December 2026.

arguments (Input)
    time (1, :) {mustBeA(time, ["numeric", "datetime", "duration"])}
    quat (4, :) double
    kwargs.Append (1, 1) logical = true
end
arguments (Output)
    rates (3, :) double
end

% Imports
import matspace.quaternions.quat_angle_diff

% check inputs
if size(quat, 2) < 2
    error('matspace:quaternions:NotEnoughPoints', ...
        'Must have a time history of at least two quaternions to calculate a rate.');
end
if length(time) ~= size(quat, 2)
    error('matspace:quaternions:SizeMismatch', ...
        'The number of times (%i) and quaternions (%i) must match.', length(time), size(quat, 2));
end

% get the time steps in seconds
delta_time = diff(time);
if isduration(delta_time)
    delta_time = seconds(delta_time);
end

% calculate the rates from the angular differences between successive points
[~, delta_angle] = quat_angle_diff(quat(:, 1:end-1), quat(:, 2:end));
rates = delta_angle ./ double(delta_time);

% optionally repeat the last rate
if kwargs.Append
    rates = [rates, rates(:, end)];
end
