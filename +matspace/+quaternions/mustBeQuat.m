function [] = mustBeQuat(q, kwargs)

% MUSTBEQUAT  validates that the input is a quaternion, or an array of them, and errors if it is not.
%
% Summary:
%     This function can be called directly or used as a validation function in an arguments block.
%     It checks that the values are real floating point numbers, that there are four rows, and
%     that every quaternion is normalized.
%
% Input:
%     q ....... : (4xN) quaternion(s) to check, may be empty [ndim]
%     Precision : |opt| (scalar) limit for how close to normalized each quaternion needs to be, default is 1e-12 [ndim]
%     AllowNans : |opt| (scalar) true/false flag to allow quaternions that are all NaNs, default is false [bool]
%
% Output:
%     None - throws an error if the input is not valid
%
% Prototype:
%     matspace.quaternions.mustBeQuat([0.5; -0.5; 0.5; 0.5]);
%     matspace.quaternions.mustBeQuat([[0; 0; 0; 1], nan(4, 1)], AllowNans=true);
%
% See Also:
%     matspace.quaternions.quat_norm, mustBeNumeric
%
% Notes:
%     1.  The scalar component is allowed to be negative, as q and -q are the same rotation.
%
% Change Log:
%     1.  Written by David C. Stauffer in December 2026 based on quat_assertions from Python.

arguments
    q
    kwargs.Precision (1, 1) double = 1e-12
    kwargs.AllowNans (1, 1) logical = false
end

% check the type and size
if ~isfloat(q) || ~isreal(q)
    throw_error('Quaternion must be real floating point values.');
end
if isempty(q)
    return
end
if ~ismatrix(q) || size(q, 1) ~= 4
    throw_error(sprintf('Quaternion must be 4xN, not %s.', join(string(size(q)), 'x')));
end

% check for NaNs
nans = isnan(q);
if any(nans, 'all')
    if ~kwargs.AllowNans
        throw_error('Quaternion must not have NaNs.');
    end
    if any(any(nans, 1) & ~all(nans, 1))
        throw_error('Quaternions with NaNs must have NaNs for every component.');
    end
    q = q(:, ~nans(1, :));
end

% check the normalization (this also finds any infinite values)
if ~all(abs(sqrt(sum(q .* q, 1)) - 1) <= kwargs.Precision)
    throw_error('Quaternion must be normalized.');
end


%% Subfunctions - throw_error
function [] = throw_error(message)

% THROW_ERROR  throws the error from the function that called mustBeQuat.

throwAsCaller(MException('matspace:BadQuat', '%s', message));