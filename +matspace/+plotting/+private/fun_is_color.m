function [out] = fun_is_color(x)

% FUN_IS_COLOR  checks whether the input is a single valid color (name, hex code or RGB triplet).
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_color('red'));
%     assert(~matspace.plotting.private.fun_is_color('not_a_color'));
%
% Change Log:
%     1.  Written in December 2026.

try
    validatecolor(x);
    out = true;
catch
    out = false;
end