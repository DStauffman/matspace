function [out] = fun_is_opts(x)

% FUN_IS_OPTS  checks whether the input is a plotting Opts instance.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_opts(matspace.plotting.Opts()));
%     assert(~matspace.plotting.private.fun_is_opts(struct()));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isa(x, 'matspace.plotting.Opts');
end