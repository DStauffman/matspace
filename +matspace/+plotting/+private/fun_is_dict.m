function [out] = fun_is_dict(x)

% FUN_IS_DICT  checks whether the input is a dictionary.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_dict(dictionary('a', 1)));
%     assert(~matspace.plotting.private.fun_is_dict(struct(a=1)));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isa(x, 'dictionary');
end