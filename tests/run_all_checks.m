% Checks code for mlint warnings, tabs, trailing whitespace, line breaks at the end of the file, and some formatting
%
% Notes:
%     1.  The mlint warnings and function lines are only checked within +matspace, but the others are for all the *.m files,
%         except for the ones generated within mex/make.
%     2.  The formatting checks are for a space after each comma, imports in alphabetical order (ignoring
%         case), and brackets around the outputs of each function.
%     3.  Text that is joined within square brackets does not need spaces after the commas.  When there are only
%         variables within the brackets, then it might be text, so those are not checked.

% folder information
package_root = matspace.paths.get_root_dir();
library_root = fullfile(package_root, '+matspace');

% find all files
all_files = [...
    dir(fullfile(library_root, '**', '*.m')); ...
    dir(fullfile(package_root, '*.m')); ...
    dir(fullfile(package_root, 'mex', 'make', '*.m')); ...
    dir(fullfile(package_root, 'mocks', '**', '*.m')); ...
    dir(fullfile(package_root, 'scripts', '**', '*.m')); ...
    dir(fullfile(package_root, 'tests', '**', '*.m'))];

total_funcs = 0;
found_probs = 0;

% run code checks
for i = 1:length(all_files)
    this_file = fullfile(all_files(i).folder, all_files(i).name);
    % whitespace checks
    lines = regexp(fileread(this_file), '\r?\n', 'split');
    bad_tabs = find(contains(lines, sprintf('\t')));
    bad_ends = find(~cellfun(@isempty, regexp(lines, '[ \t]+$', 'once')));
    notes = [...
        arrayfun(@(x) struct(line=x, message='Line contains a tab.'), bad_tabs), ...
        arrayfun(@(x) struct(line=x, message='Line has trailing whitespace.'), bad_ends)];
    if length(lines) > 1 && isempty(lines{end})
        notes = [notes, struct(line=length(lines), message='File ends with a line break.')]; %#ok<AGROW>
    end
    % formatting checks, which ignore anything within text or comments
    code = regexprep(lines, '"[^"]*"', '"');
    code = regexprep(code, '(?<![\w\)\]\}''.])''(''''|[^''])*''', '\$');
    code = regexprep(code, '(%|\.\.\.).*$', '');
    bad_commas = find_bad_commas(code);
    notes = [notes, arrayfun(@(x) struct(line=x, message='Comma is not followed by a space.'), bad_commas)]; %#ok<AGROW>
    imports = lower(regexp(code, '(?<=^\s*import\s+)[\w.]+', 'match', 'once'));
    for j = 2:length(imports)
        if ~isempty(imports{j}) && ~isempty(imports{j-1}) && ~issorted(imports(j-1:j))
            notes = [notes, struct(line=j, message='Import is not in alphabetical order.')]; %#ok<AGROW>
        end
    end
    % checks for just the library
    if startsWith(this_file, [library_root,filesep])
        bad_funcs = find(~cellfun(@isempty, regexp(code, '^\s*function\s+[^\[\s]', 'once')));
        notes = [notes, arrayfun(@(x) struct(line=x, message='Function outputs are not within brackets.'), bad_funcs)]; %#ok<AGROW>
        info = checkcode(this_file, '-struct');
        for j = 1:length(info)
            notes = [notes, struct(line=info(j).line, message=info(j).message)]; %#ok<AGROW>
        end
    end
    % display any problems
    if ~isempty(notes)
        total_funcs = total_funcs + 1;
        fprintf(1, 'Checking <a href="matlab: matlab.desktop.editor.openAndGoToLine(''%s'', %d);">%s</a>\n', ...
            this_file, notes(1).line(1), this_file);
        for j = 1:length(notes)
            found_probs = found_probs + 1;
            this_note = notes(j);
            fprintf(1, '    Line %i, %s\n', this_note.line(1), this_note.message);
        end
    end
end

if total_funcs > 0
    fprintf(1, '\n%i files contained a total of %i issues.\n', total_funcs, found_probs);
    throw(MException('matspace:tests:CodeChecks', 'Code checks found problems in the source.'));
end


%% Subfunctions - find_bad_commas
function [bad_lines] = find_bad_commas(code)

% FIND_BAD_COMMAS  finds the lines with commas that should have a space after them.
%
% Notes:
%     1.  The comments must already be removed, and any text replaced by $ for characters or " for strings.

text = [char(join(string(code), newline)),newline];
line_num = cumsum([1, text(1:end-1) == newline]);
is_bad = false(size(text));
brackets = zeros(1, 0);  % locations of the brackets that are currently open
commas = {};  % locations of the commas without spaces that are directly within each of those
is_text = false(1, 0);  % whether each of those directly contains any characters
for ix = regexp(text, '[\[\](){},$]')
    switch text(ix)
        case {'(', '[', '{'}
            brackets(end+1) = ix; %#ok<AGROW>
            commas{end+1} = zeros(1, 0); %#ok<AGROW>
            is_text(end+1) = false; %#ok<AGROW>
        case {')', ']', '}'}
            if isempty(brackets)
                continue
            end
            if text(ix) == ']' && ~isempty(commas{end})
                % only keep the ones that can't be joining text
                is_output = ~isempty(regexp(text(ix+1:end), '^\s*=(?!=)', 'once'));
                inside = text(brackets(end)+1:ix-1);
                while contains(inside, {'(', '[', '{'})
                    % drop anything that is nested further down
                    inside = regexprep(inside, '[(\[{][^()\[\]{}]*[)\]}]', '');
                end
                not_text = ~isempty(regexp(inside, '(?<![\w.])[\d.]+(e[-+]?\d+)?\s*(,|$)|["~]', 'once'));
                if is_text(end) || ~(is_output || not_text)
                    commas{end} = zeros(1, 0);
                end
            end
            is_bad(commas{end}) = true;
            brackets(end) = [];
            commas(end) = [];
            is_text(end) = [];
        case ','
            if ~isspace(text(ix+1))
                if isempty(brackets)
                    is_bad(ix) = true;
                else
                    commas{end}(end+1) = ix;
                end
            end
        otherwise
            if ~isempty(is_text)
                is_text(end) = true;
            end
    end
end
bad_lines = unique(line_num(is_bad));
end