function [out] = fun_is_colormap(x)

% FUN_IS_COLORMAP  checks whether the input is a valid colormap.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_colormap(parula(8)));
%     assert(~matspace.plotting.private.fun_is_colormap([1 2]));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

out = (ischar(x) && validatecolor(x)) || isempty(x) || ...
    (isnumeric(x) && size(x, 2) == 3) || isa(x, 'matspace.plotting.colors.ColorMap');