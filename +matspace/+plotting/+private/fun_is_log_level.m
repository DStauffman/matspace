function [out] = fun_is_log_level(x)

% FUN_IS_LOG_LEVEL  checks whether the input is a log level, from 0 to 20.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_log_level(10));
%     assert(~matspace.plotting.private.fun_is_log_level(-1));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isscalar(x) && isnumeric(x) && x >= 0 && x <= 20;
end