function [out] = fun_is_data(x)

% FUN_IS_DATA  checks whether the input is a valid data stream.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_data(rand(3, 10)));
%     assert(~matspace.plotting.private.fun_is_data('text'));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isnumeric(x) || iscell(x) || iscategorical(x);
end