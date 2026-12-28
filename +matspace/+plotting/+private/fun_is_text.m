function [out] = fun_is_text(x)

% FUN_IS_TEXT  checks whether the input is a single text entry.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_text("text"));
%     assert(~matspace.plotting.private.fun_is_text(["a", "b"]));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = (ischar(x) && (isempty(x) || size(x, 1) == 1)) || (isstring(x) && isscalar(x));
end