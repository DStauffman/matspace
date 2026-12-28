function [out] = fun_is_bool(x)

% FUN_IS_BOOL  checks whether the input is a single boolean.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_bool(true));
%     assert(~matspace.plotting.private.fun_is_bool(1));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isscalar(x) && islogical(x);
end