function [value, unmatched] = kwargs_pop(unmatched, key, default)

% KWARGS_POP  gets a value from a structure of arguments and removes it, or uses the default if not found.
%
% Input:
%     unmatched : (struct) unmatched arguments from the input parser
%     key ..... : (row) name of the argument to find [char]
%     default . : (any) value to use if the argument is not found
%
% Output:
%     value ... : (any) value of the argument
%     unmatched : (struct) remaining arguments
%
% Prototype:
%     unmatched = struct(Units='m', Name='Test');
%     [value, unmatched] = matspace.plotting.private.kwargs_pop(unmatched, 'Units', 'sec');
%     assert(strcmp(value, 'm'));
%     assert(~isfield(unmatched, 'Units'));
%
% See Also:
%     inputParser
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

if isfield(unmatched, key)
    value = unmatched.(key);
    unmatched = rmfield(unmatched, key);
else
    value = default;
end