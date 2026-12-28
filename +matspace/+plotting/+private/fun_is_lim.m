function [out] = fun_is_lim(x)

% FUN_IS_LIM  checks whether the input is a valid pair of axis limits, or empty.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_lim([0 1]));
%     assert(~matspace.plotting.private.fun_is_lim([0 1 2]));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isempty(x) || length(x) == 2;
end