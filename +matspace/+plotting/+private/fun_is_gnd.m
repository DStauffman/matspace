function [out] = fun_is_gnd(x)

% FUN_IS_GND  checks whether the input is a valid Kalman filter structure, or empty.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_gnd(struct(name='KF1')));
%     assert(~matspace.plotting.private.fun_is_gnd(5));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isempty(x) || isstruct(x);
end