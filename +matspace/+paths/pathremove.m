function [folders] = pathremove(location, exclude)

% PATHREMOVE  removes all the paths recursively.
%
% Summary:
%     This functions recursively removes all paths below the input location,
%     or if not specified, it's based on the location of the pathremove.m function.
%     This is basically rmpath(genpath(location))
%
% Input:
%     location : optional (row) string specifying folder location [char]
%
% Output:
%     none - displays info to command window
%
% Prototype:
%     % remove library from path
%     old_path = path;
%     matspace.paths.pathremove;
%
%     % clean up by restoring path for continuing use
%     path(old_path);
%
% See Also:
%     matspace.paths.pathset
%
% Change Log:
%     1.  Written by Scott Sims in 2008, originally for EKF.
%     2.  Duplicated and updated by David C. Stauffer in Feb 2009 to specify an option argument in.
%     3.  Updated by David C. Stauffer in Dec 2009 to pass PGPR_1030 and fix bug for not removing root path.
%     4.  Incorporated by David C. Stauffer into matspace library in November 2016.
%     5.  Updated by David C. Stauffer in April 2020 to put into a package.
%     6.  Updated by David C. Stauffer in December 2026 to also remove the root folder when not given a location.
%     7.  Updated by David C. Stauffer in January 2027 to ignore empty inputs.

%% Arguments
arguments
    location {mustBeTextScalar} = ''
    exclude {mustBeText} = ''
end

%% hard-coded exclusions
exclusions = ["\.git", "\.svn", "\mex\make", "\MEX\make", "/.git", "/.svn", "/mex/make", "/MEX/make"];

%% use specified path, or path of function itself
% default to the location of the library
if strlength(location) == 0
    path_name = mfilename('fullpath');
    ix        = strfind(path_name, filesep);
    location  = path_name(1:ix(end-2)-1);
end
% add any specified exclusions, ignoring empty text as it would match every folder
extra = string(cellstr(exclude));
exclusions = [exclusions, extra(strlength(extra) > 0)];

%% find the established paths
established = string(path).split(pathsep);

%% find the paths to remove
folders = string(genpath(location)).split(pathsep);
% remove any empty paths (usually caused by a trailing pathsep returned from genpath
folders(strlength(folders) == 0) = [];
% remove any excluded folders
folders(contains(folders, exclusions)) = [];
% find those to actually remove
remove = intersect(established, folders);

%% remove the folders and display results
if ~isempty(remove)
    rmpath(remove.join(pathsep));
    disp('DESCOPED:');
    disp(remove);
end