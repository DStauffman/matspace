function [n, u, s] = combine_sets(n1, u1, s1, n2, u2, s2)

% COMBINE_SETS  combines the mean and standard deviations for two non-overlapping sets of data.
%
% Summary:
%     This function combines two non-overlapping data sets, given a number of samples, mean
%     and standard deviation for the two data sets.  It first calculates the total number of samples
%     then calculates the total mean using a weighted average, and then calculates the combined
%     standard deviation using an equation found on wikipedia.  It also checks for special cases
%     where either data set is empty or if only one total point is in the combined set.
%
% Input:
%     n1 : (scalar) number of points in data set 1
%     u1 : (scalar) mean of data set 1
%     s1 : (scalar) standard deviation of data set 1
%     n2 : (scalar) number of points in data set 2
%     u2 : (scalar) mean of data set 2
%     s2 : (scalar) standard deviation of data set 2
%
% Output:
%     n  : (scalar) number of points in the combined data set
%     u  : (scalar) mean of the combined data set
%     s  : (scalar) standard deviation of the combined data set
%
% Prototype:
%     n1 = 5;
%     u1 = 1;
%     s1 = 0.5;
%     n2 = 10;
%     u2 = 2;
%     s2 = 0.25;
%     [n, u, s] = matspace.stats.combine_sets(n1, u1, s1, n2, u2, s2);
%
% See Also:
%     mean, std
%
% Reference:
%     http://en.wikipedia.org/wiki/Standard_deviation#Sample-based_statistics, on 8/7/12
%
% Change Log:
%     1.  Written by David C. Stauffer in July 2012.
%     2.  Updated by David C. Stauffer in April 2020 to put into a package.
%     3.  Updated by David C. Stauffer in December 2026 to fix round-off errors and results when one set is empty.
%     4.  Updated by David C. Stauffer in December 2026 to use matspace error identifiers.

arguments
    n1 (1, 1) double
    u1 (1, 1) double
    s1 (1, 1) double
    n2 (1, 1) double
    u2 (1, 1) double
    s2 (1, 1) double
end

% combine total number of samples
n = n1 + n2;

% check for zero case
if n == 0
    u = 0;
    s = 0;
    return
end

% check for either data set being empty, in which case its mean and standard deviation don't matter
if n1 == 0
    u = u2;
    s = s2;
    return
end
if n2 == 0
    u = u1;
    s = s1;
    return
end

% check for bad sizes, as two non-empty sets must have at least two points
if n1 < 1 || n2 < 1
    error('matspace:stats:BadSetSize', 'Data sets must be empty or have at least one item.');
end

% calculate the combined mean
u = 1/n * (n1*u1 + n2*u2);

% calculate the combined standard deviation (in a form that can't be negative due to round-off)
s = realsqrt(1/(n-1) * ((n1-1)*s1^2 + (n2-1)*s2^2 + n1*n2/n*(u1-u2)^2));