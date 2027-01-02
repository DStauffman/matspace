function [y] = unit(x, dim)

% UNIT  creates a unit vector along the specified dimension.
%
% Input:
%     x   : array of vectors
%     dim : |opt| dimension to process along, defaults to first non-singleton dimension
%
% Output:
%     y   : normalized array of vectors
%
% Prototype:
%     x = [1 1 1 1; 2 3 2 3; 4 5 6 7];
%     y = matspace.utils.unit(x, 2);
%
% See Also:
%     matspace.utils.rms, rms, vecnorm
%
% Change Log:
%     1.  Added to the matspace library in December 2015.
%     2.  Updated by David C. Stauffer in April 2020 to put into a package.
%     3.  Updated by David C. Stauffer in January 2027 to use arguments.

arguments
    x {mustBeNumeric}
    dim {mustBeScalarOrEmpty, mustBeInteger, mustBePositive} = find(size(x) > 1, 1, 'first')
end

% scalars do not have a non-singleton dimension
if isempty(dim)
    dim = 1;
end

% calculate unit vector
y = x ./ realsqrt(sum(x.*conj(x), dim));