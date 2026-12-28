function [value] = str2num_safer(str)

% STR2NUM_SAFER  converts a string to double, but allows some operations, such as multiplication.
%
% Summary:
%     Calls str2double first, if that works, then good.  If not, then check for allowed characters
%     and then call eval.
%
% Input:
%     str : (char) string to evaluate
%
% Output:
%     value : (scalar) numeric value of str, NaN if invalid
%
% Prototype:
%     value = matspace.utils.str2num_safer('60');
%     assert(value == 60);
%     value = matspace.utils.str2num_safer('30*3600');
%     assert(value == 108000);
%     value = matspace.utils.str2num_safer('rm -rf *');
%     assert(isnan(value));
%
% See Also:
%     str2double, eval
%
% Change Log:
%     1.  Written by David C. Stauffer in July 2018.
%     2.  Updated by David C. Stauffer in April 2020 to put into a package.
%     3.  Updated by David C. Stauffer in December 2026 to return NaN for invalid expressions.

% nominal output based on str2double function
value = str2double(str);

% check for more complicated cases
if isnan(value)
    % if not just a simple number, then check for allowed characters
    allowed = '0123456789.*';
    for i = 1:length(str)
        this_char = str(i);
        if ~contains(allowed, this_char)
            % if any characters are not allowed, return NaN
            value = nan;
            return
        end
    end
    % do eval if all characters are valid
    try
        value = eval(str);
    catch
        % not a valid expression, such as being empty or having a trailing operator
        value = nan;
    end
    if isempty(value)
        value = nan;
    end
end