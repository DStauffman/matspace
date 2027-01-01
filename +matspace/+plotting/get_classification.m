function [classification, caveat] = get_classification(classify)

% GET_CLASSIFICATION  gets the classification and any caveats from the text in opts.
%
% Input:
%     classify : (row) string specifying text to put on plots for classification purposes [char]
%
% Output:
%     classification : (row) string specifying classification to use, from {'U', 'C', 'S', 'T'} [char]
%     caveat ....... : (row) string specifying the extra caveats beyond the main classification [char]
%
% Prototype:
%     classify = 'UNCLASSIFIED//MADE UP CAVEAT';
%     [classification, caveat] = matspace.plotting.get_classification(classify);
%     assert(strcmp(classification, 'U'));
%     assert(strcmp(caveat, '//MADE UP CAVEAT'));
%
% See Also:
%     matspace.plotting.plot_classification
%
% Change Log:
%     1.  Written by David C. Stauffer in March 2020.
%     2.  Updated by David C. Stauffer in April 2020 to put into a package.
%     3.  Updated by David C. Stauffer in December 2026 to allow strings.
%     4.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

% check for empty case, default to unclassified
if isempty(char(classify))
    % DCS: modify this section if you want a different default on your system (potentially put into a file instead?)
    classification = '';
    caveat         = '';
    return
end

% get the classification based solely on the first letter and check that it is valid
classify       = char(classify);
classification = classify(1);
if ~any(strcmp(classification, {'U', 'C', 'S', 'T'}))
    error('matspace:plotting:BadClassification', 'Unexpected classification of "%s" found', classification);
end

% pull out anything past the first // as the caveat(s)
slashes = strfind(classify, '//');
if isempty(slashes)
    caveat = '';
else
    caveat = classify(slashes(1):end);
end