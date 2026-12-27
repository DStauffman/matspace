function [tests_dir] = get_tests_dir()

% GET_TESTS_DIR  gets the location of the tests directory of the matspace library.
%
% Input:
%     None
%
% Output:
%     tests_dir : (str) tests directory [char]
%
% Prototype:
%     tests_dir = matspace.paths.get_tests_dir();
%     assert(isfolder(tests_dir));
%
% See Also:
%     matspace.paths.get_root_dir, mfilename
%
% Change Log:
%     1.  Written by David C. Stauffer in December 2015 for inclusion in matspace library.
%     2.  Updated by David C. Stauffer in March 2019 to put path functions into a package.

% Imports
import matspace.paths.get_root_dir

% keep the path name up to the second to last file separator
tests_dir = fullfile(get_root_dir(), 'tests');