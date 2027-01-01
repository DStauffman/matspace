% Checks code for mlint warnings, tabs, trailing whitespace and line breaks at the end of the file
%
% Notes:
%     1.  The mlint warnings are only checked within +matspace, but the others are for all the *.m files,
%         except for the ones generated within mex/make.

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
    % mlint checks
    if startsWith(this_file, [library_root, filesep])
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