function [mask] = first_mask(bool_array)

% FIRST_MASK  gets the column index for the first time the boolean is true for each row.
%
% Input:
%     bool_array : (AxB) boolean array of whether on ART [bool]
%
% Output:
%     mask ..... : (AxB) boolean array where every line will only have one true at the first instance of ART [bool]
%
% Prototype:
%     bool_array = [0 0 0; 1 0 0; 0 1 0; 0 0 1; 1 1 0; 1 0 1; 0 1 1; 1 1 1];
%     mask       = matspace.utils.first_mask(bool_array);
%     assert(all(all(mask == [0 0 0; 1 0 0; 0 1 0; 0 0 1; 1 0 0; 1 0 0; 0 1 0; 1 0 0])));
%
% Change Log:
%     1.  Written by David C. Stauffer in Jan 2015.
%     2.  Added by David C. Stauffer to the matspace library in December 2015.
%     3.  Updated by David C. Stauffer in April 2020 to put into a package.
%     4.  Updated by David C. Stauffer in December 2026 to handle more than one gap between true values.

% keep the true values that are the first one in their row
bool_array = logical(bool_array);
mask       = bool_array & cumsum(bool_array, 2) == 1;