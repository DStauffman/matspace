function [out] = fun_is_bound(x)

% FUN_IS_BOUND  checks whether the input is a time bound.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_bound(-inf));
%     assert(~matspace.plotting.private.fun_is_bound('text'));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isscalar(x) && (isnumeric(x) || isdatetime(x));
end