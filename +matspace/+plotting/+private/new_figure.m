function [fig] = new_figure(kwargs)

% NEW_FIGURE  creates a figure, and sets its theme on the versions of MATLAB that have them.
%
% Input:
%     Name .. : |opt| (row) name of the figure, default is empty [char]
%     Visible : |opt| (row) whether the figure is visible, from {'on', 'off'}, default is 'on' [char]
%     Theme . : |opt| (row) figure theme, from {'light', 'dark', 'auto'}, default is 'light' [char]
%
% Output:
%     fig : (scalar) figure handle [figure]
%
% Prototype:
%     fig = matspace.plotting.private.new_figure(Name='Test', Visible='off');
%     assert(strcmp(fig.Name, 'Test'));
%
%     % Close plot
%     close(fig);
%
% See Also:
%     figure, matspace.plotting.private.create_figure
%
% Notes:
%     1.  Themes were added in R2025a.  Before that, figures are always light, so the theme is ignored.
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2027.

arguments
    kwargs.Name {mustBeTextScalar} = ''
    kwargs.Visible {mustBeMember(kwargs.Visible, ["on", "off"])} = 'on'
    kwargs.Theme {mustBeMember(kwargs.Theme, ["light", "dark", "auto"])} = 'light'
end

if isMATLABReleaseOlderThan('R2025a')
    fig = figure(Name=kwargs.Name, Visible=kwargs.Visible);
else
    fig = figure(Name=kwargs.Name, Visible=kwargs.Visible, Theme=kwargs.Theme);
end