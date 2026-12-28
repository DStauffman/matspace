function [out] = fun_is_groups(x)

% FUN_IS_GROUPS  checks whether the input is a valid grouping of states.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_groups({1:3, 4:6}));
%     assert(~matspace.plotting.private.fun_is_groups(1:6));
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2026.

    out = isempty(x) || (iscell(x) && all(cellfun(@isvector, x)));
end