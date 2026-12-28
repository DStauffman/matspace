function [out] = fun_is_2nd_units(x)

% FUN_IS_2ND_UNITS  checks whether the input is a valid second units specification.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_2nd_units({'mm', 1000}));
%     assert(~matspace.plotting.private.fun_is_2nd_units([1 2 3]));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    import matspace.plotting.private.fun_is_text
    out = isempty(x) || (isnumeric(x) && isscalar(x)) || fun_is_text(x) || ...
        (iscell(x) && length(x) == 2 && fun_is_text(x{1}) && isnumeric(x{2}));
end