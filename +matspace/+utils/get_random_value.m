function [value] = get_random_value(distribution, num, coeffs, minmax, kwargs)

% GET_RANDOM_VALUE  gets a random value using the given distribution and coefficients.
%
% Input:
%     distribution : (char) the distribution to use, from {'None', 'Uniform', 'Normal', 'Beta', 'Gamma', 'Triangular'}
%
% Output:
%     value : (num) a random value sampled from the given distribution
%
% Prototype:
%     num = [10000, 1];
%     edges = 0:10;
%     values = matspace.utils.get_random_value('None', num, 5);
%     histogram(values, edges);
%
%     values = matspace.utils.get_random_value('Uniform', num, [0, 10]);
%     histogram(values, edges);
%
%     values = matspace.utils.get_random_value('Normal', num, [5, 3]);
%     histogram(values, edges);
%
%     values = 10 * matspace.utils.get_random_value('Beta', num, [2, 3]);
%     histogram(values, edges);
%
%     values = matspace.utils.get_random_value('Gamma', num, [1, 2]);
%     histogram(values, edges);
%
%     values = matspace.utils.get_random_value('Triangular', num, [0, 4, 10]);
%     histogram(values, edges);
%
% Change Log:
%     1.  Written by David C. Stauffer in June 2018.
%     2.  Updated by David C. Stauffer in October 2022 to not require any special toolboxes.
%     3.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

arguments
    distribution (1, :) char
    num {mustBeNumeric, mustBeReal} = 1
    coeffs (1, :) {mustBeNumeric, mustBeReal, mustBeLessThanXElems(coeffs, 4), mustHaveXCoeffs(distribution, coeffs)} = []
    minmax (1, :) {mustBeNumeric, mustBeReal, mustBeLessThanXElems(minmax, 2)} = []
    kwargs.use_toolbox (1, 1) logical = true
end

% Imports
import matspace.coder.betarnd_mex
import matspace.coder.gamrnd_mex

% Aliases
use_toolbox = kwargs.use_toolbox;  % Requires Statistics and Machine Learning Toolbox if set to true

% split to the appropriate distribution
switch lower(distribution)
    case 'none'
        if isempty(coeffs)
            value = ones(num);
        else
            value = repmat(coeffs(1), num);
        end
        value = apply_minmax(value, minmax);
    case 'uniform'
        % Note: coeffs or min/max mean the same thing for a uniform distribution (TODO: is this true?)
        if use_toolbox
            if isempty(coeffs)
                coeffs = [0, 1];
            end
            pd = makedist('Uniform', coeffs(1), coeffs(2));
            if ~isempty(minmax)
                pd = truncate(pd, minmax(1), minmax(2));
            end
            value = pd.random(num);
        else
            if isempty(coeffs)
                value = rand(num);
            else
                value = rand(num) * (coeffs(2)-coeffs(1)) + coeffs(1);
            end
            value = apply_minmax(value, minmax);
        end
    case 'normal'
        if use_toolbox
            if isempty(coeffs)
                coeffs = [0, 1];
            end
            pd = makedist('Normal', coeffs(1), coeffs(2));
            if ~isempty(minmax)
                pd = truncate(pd, minmax(1), minmax(2));
            end
            value = pd.random(num);
        else
            if isempty(coeffs)
                value = randn(num);
            else
                value = coeffs(1) + randn(num) * coeffs(2);
            end
            value = apply_minmax(value, minmax);
        end
    case 'beta'
        if isempty(coeffs)
            coeffs = [1, 1];
        end
        if use_toolbox
            pd = makedist('Beta', coeffs(1), coeffs(2));
            if ~isempty(minmax)
                pd = truncate(pd, minmax(1), minmax(2));
            end
            value = pd.random(num);
        else
            if isscalar(num)
                num = [num num];
            end
            value = betarnd_mex(coeffs(1), coeffs(2), num(1), num(2));
            value = apply_minmax(value, minmax);
        end
    case 'gamma'
        if isempty(coeffs)
            coeffs = [1, 1];
        end
        if use_toolbox
            pd = makedist('Gamma', coeffs(1), coeffs(2));
            if ~isempty(minmax)
                pd = truncate(pd, minmax(1), minmax(2));
            end
            value = pd.random(num);
        else
            if isscalar(num)
                num = [num num];
            end
            value = gamrnd_mex(coeffs(1), coeffs(2), num(1), num(2));
            value = apply_minmax(value, minmax);
        end
    case 'triangular'
        if isempty(coeffs)
            coeffs = [0, 0.5, 1];
        end
        if use_toolbox
            pd = makedist('Triangular', coeffs(1), coeffs(2), coeffs(3));
            if ~isempty(minmax)
                pd = truncate(pd, minmax(1), minmax(2));
            end
            value = pd.random(num);
        else
            a = coeffs(1);
            b = coeffs(2);
            c = coeffs(3);
            if ~(a <= b && b <= c)
                error('matspace:utils:BadCoefficients', 'Require a <= b <= c for a triangular distribution.');
            end
            Fc = (b - a) / (c - a);
            U = rand(num);
            ix = U < Fc;
            value = nan(size(U));
            value(ix) = a + realsqrt(U(ix) * (c - a) * (b - a));
            value(~ix) = c - realsqrt((1 - U(~ix)) * (c - a) * (c - b));
            value = apply_minmax(value, minmax);
        end
    otherwise
        error('matspace:utils:BadDistribution', 'Unexpected value for distribution: "%s"', distribution');
end


%% Subfunctions - apply_minmax
function [value] = apply_minmax(value, minmax)

% APPLY_MINMAX  limits the values to the given minimum and maximum.

if ~isempty(minmax)
    value(value < minmax(1)) = minmax(1);
    value(value > minmax(2)) = minmax(2);
end


%% Subfunctions - mustBeLessThanXElems
function [] = mustBeLessThanXElems(a, b)

% MUSTBELESSTHANXELEMS  checks that there are no more than the given number of elements.

if length(a) > b
    eidType = 'matspace:utils:TooManyElements';
    msgType = 'Input must be a less than %i elements, upper triangular matrix.';
    throwAsCaller(MException(eidType, msgType, b));
end


%% Subfunctions - mustHaveXCoeffs
function [] = mustHaveXCoeffs(dist, coeffs)

% MUSTHAVEXCOEFFS  checks that the distribution has the right number of coefficients.

switch lower(dist)
    case 'none'
        num_coeffs = 1;
    case 'uniform'
        num_coeffs = 2;
    case 'normal'
        num_coeffs = 2;
    case 'beta'
        num_coeffs = 2;
    case 'gamma'
        num_coeffs = 2;
    case 'triangular'
        num_coeffs = 3;
    otherwise
        eidType = 'matspace:utils:BadDistribution';
        msgType = 'Unexpected Distribution of %s.';
        throwAsCaller(MException(eidType, msgType, dist));
end
if ~isempty(coeffs) && length(coeffs) ~= num_coeffs
    eidType = 'matspace:utils:WrongNumCoefficients';
    msgType = 'Distribution %s must have %i coefficients.';
    throwAsCaller(MException(eidType, msgType, dist, num_coeffs));
end