function [out] = fun_is_time(x)

% FUN_IS_TIME  checks whether the input is a valid time entry, or cell array of them.
%
% Input:
%     x : (any) input to check
%
% Output:
%     out : (scalar) true/false flag for whether the input is valid [bool]
%
% Prototype:
%     assert(matspace.plotting.private.fun_is_time(0:10));
%     assert(~matspace.plotting.private.fun_is_time('text'));
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

    out = sub_is_time(x) || (iscell(x) && all(cellfun(@sub_is_time, x)));
end


%% Subfunctions - sub_is_time
function [out] = sub_is_time(x)
    % Check whether the input is a valid time entry.
    out = (isnumeric(x) || isdatetime(x)) && (isempty(x) || isvector(x));
end