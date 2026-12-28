function [out] = fun_is_quat(x)

% FUN_IS_QUAT  checks whether the input is a valid quaternion, or history of them.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_quat([0; 0; 0; 1]));
%     assert(~matspace.plotting.private.fun_is_quat([1 2 3]));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = (isnumeric(x) && (isempty(x) || ((isvector(x) && length(x) == 4))) || size(x, 1) == 4) || (iscell(x) && length(x) == 4);
end