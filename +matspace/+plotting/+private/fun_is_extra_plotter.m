function [out] = fun_is_extra_plotter(x)

% FUN_IS_EXTRA_PLOTTER  checks whether the input is a function handle for extra plotting, or empty.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_extra_plotter(@(fig, ax) disp(fig)));
%     assert(~matspace.plotting.private.fun_is_extra_plotter(5));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = isempty(x) || isa(x, 'function_handle');
end