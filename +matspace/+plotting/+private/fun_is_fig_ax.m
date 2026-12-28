function [out] = fun_is_fig_ax(x)

% FUN_IS_FIG_AX  checks whether the input is a valid FigAx specification.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_fig_ax({{1, 2}, {1, 3}}));
%     assert(~matspace.plotting.private.fun_is_fig_ax(5));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isempty(x) || (iscell(x) && (all(cellfun(@length, x) == 2) || all(cellfun(@isempty, x))));
end