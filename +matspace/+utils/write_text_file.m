function [] = write_text_file(filename, text)

% WRITE_TEXT_FILE  Write given text out to a file.
%
% Input:
%     filename : (string) specifying the name of the file to write [char]
%     text : (string) text to write to the file [char]
%
% Output:
%     None
%
% Prototype:
%     filename = 'temp_file.txt';
%     text = ["Some text"; "Another Line"];
%     matspace.utils.write_text_file(filename, text);
%
%     % clean-up
%     delete(filename);
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2018.
%     2.  Updated by David C. Stauffer in April 2020 to put into a package.
%     3.  Updated by David C. Stauffer in December 2026 to write an empty file when there are no lines.
%     4.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

% open file for writing
fid = fopen(filename, 'wt');
if fid == -1
    error('matspace:utils:BadFileOpen', 'Unable to open "%s" for writing.', filename);
end

% check or simple character array case
if ischar(text)
    % write out all at once
    fprintf(fid, '%s', text);
elseif ~isempty(text)
    % if cell or string array, then write line by line
    for i = 1:length(text)-1
        fprintf(fid, '%s\n', text{i});
    end
    fprintf(fid, '%s', text{end});
end

% close file
fclose(fid);