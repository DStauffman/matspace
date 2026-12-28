function [out] = fun_is_dt(x)

% FUN_IS_DT  checks whether the input is a numeric or duration scalar.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_dt(seconds(1)));
%     assert(~matspace.plotting.private.fun_is_dt([1 2]));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isscalar(x) && (isnumeric(x) || isduration(x));
end