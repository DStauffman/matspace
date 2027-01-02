function [varargout] = load_check(filename, varargin)

% LOAD_CHECK  loads the specified variables from file, but converts missing ones to warnings
%             and returns empties in those cases rather than erroring out.
%
% Input:
%     filename : (char) Name of file to be loaded
%     varargin : |opt| (char) Names of variables to load
%
% Output:
%   varargout : variables loaded from file
%
% Prototype:
%     x = 1;
%     y = 2;
%     save('temp_data.mat', 'x', 'y');
%     [x, y, z] = matspace.utils.load_check('data.mat', 'x', 'y', 'z');
%
%     % clean-up
%     delete('temp_data.mat');
%
% Notes:
%     1.  If variable names are not specified, full contents of file are returned as a struct.
%
% Change Log:
%     1.  Borrowed and slightly modified from RECAP version by David C. Stauffer in August 2019.
%     2.  Updated by David C. Stauffer in April 2020 to put into a package.
%     3.  Updated by David C. Stauffer in December 2026 to use matspace error identifiers.
%     4.  Updated by David C. Stauffer in January 2027 to use arguments.

%% Arguments
arguments
    filename {mustBeTextScalar}
end
arguments (Repeating)
    varargin {mustBeTextScalar}
end

%% Check inputs
if ~isempty(varargin) && nargout ~= length(varargin)
    error('matspace:utils:OutputMismatch', 'Number of outputs must match number of inputs.');
end

%% Preallocate output
% initialize output as empty
varargout = cell(1, nargout);

%% Read file
if isfile(filename)
    % load specified variables
    val = load(filename, varargin{:});
    % load will return a struct with fields corresponding to each
    % requested variable it found in the file, in unknown order
else
    % this function is intended to "cover" for missing files
    % throw a warning message instead of an error
    warning('matspace:utils:FileNotFound', 'File not found: "%s"', filename);
    return
end

%% Deal with output
% load creates val as a struct: copy fields to appropriate outputs
if ~isempty(varargin) && isstruct(val)
    for ivar = 1:nargout
        % locate requested variable in the struct
        if isfield(val, varargin{ivar})
            % variable found: assign output
            varargout{ivar} = val.(varargin{ivar});
        end
    end
else
    % return complete contents of file in struct form
    varargout{1} = val;
end