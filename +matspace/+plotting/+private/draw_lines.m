function [line] = draw_lines(datashaders, this_time, this_data, plot_func, this_axes, kwargs)

% DRAW_LINES  draws the lines and markers for one channel of data.
%
% Input:
%     datashaders ... : (any) currently unused
%     this_time ..... : (1xN) time points [num or datetime]
%     this_data ..... : (1xN) data points [num]
%     plot_func ..... : (function handle) function to plot with, such as plot_linear or plot_zoh
%     this_axes ..... : (scalar) axes handle
%     Symbol ........ : (row) line and marker style, such as '.-' [char]
%     MarkerSize .... : (scalar) size of the markers [num]
%     Color ......... : (1x3) RGB color of the line [num]
%     Label ......... : (row) name of the line for the legend [char]
%     ZOrder ........ : (scalar) currently unused
%     MarkerFaceColor : |opt| (row) or (1x3) color to fill the markers with, default is "none" [char or num]
%     UseDatashader . : |opt| (scalar) true/false flag for datashader, which is not yet implemented, default is false [bool]
%     DatashaderPts . : |opt| (scalar) number of points above which datashader applies, default is 2000 [num]
%
% Output:
%     line : (1xN) line handles
%
% Prototype:
%     fig = figure(Visible='off');
%     ax = axes(fig);
%     line = matspace.plotting.private.draw_lines([], 0:10, rand(1, 11), @matspace.plotting.private.plot_linear, ax, ...
%         Symbol='.-', MarkerSize=4, Color=[0 0 1], Label='Data', ZOrder=5);
%     assert(isscalar(line));
%
%     % Close plot
%     close(fig);
%
% See Also:
%     matspace.plotting.private.plot_linear, matspace.plotting.private.plot_zoh
%
% Change Log:
%     1.  Written by David C. Stauffer in January 2026.

arguments
    datashaders %#ok<INUSA>
    this_time
    this_data
    plot_func
    this_axes
    kwargs.Symbol (1, :) {mustBeTextScalar}
    kwargs.MarkerSize (1, 1) double
    kwargs.Color (1, 3) double
    kwargs.Label (1, :) {mustBeTextScalar}
    kwargs.ZOrder (1, 1) double
    kwargs.MarkerFaceColor = "none" % : str | tuple[float, float, float, float] = "none",
    kwargs.UseDatashader (1, 1) logical = false
    kwargs.DatashaderPts (1, 1) double = 2000
end

symbol = kwargs.Symbol;
markersize = kwargs.MarkerSize;
color = kwargs.Color;
label = kwargs.Label;
zorder = kwargs.ZOrder; %#ok<NASGU>  % TODO: remove zorder entirely as Matlab doesn't use this concept?
markerfacecolor = kwargs.MarkerFaceColor;
use_datashader = kwargs.UseDatashader;
datashader_pts = kwargs.DatashaderPts;

if use_datashader && numel(this_time) > datashader_pts
    error('matspace:plotting:NotImplemented', 'Not yet implemented.');
    % ix_spot = np.round(np.linspace(0, this_time.size - 1, datashader_pts)).astype(int)
    % if not np.issubdtype(this_data.dtype, np.number):
    %     (categories, ix_extras) = np.unique(this_data, return_index=True)
    %     temp_data = pd.Categorical(this_data, categories=categories[np.argsort(ix_extras)], ordered=True)
    %     ix_spot = np.union1d(ix_spot, ix_extras)
    %     line = plot_func(
    %         this_axes,
    %         this_time[ix_spot],
    %         this_data[ix_spot],
    %         symbol[0],
    %         markersize=markersize,
    %         markerfacecolor=markerfacecolor,
    %         label=label,
    %         color=color,
    %         zorder=zorder,
    %         linestyle="none",
    %     )
    %     datashaders.append({"time": this_time, "data": temp_data.codes, "ax": this_axes, "color": color})  # type: ignore[typeddict-item]
    % else:
    %     line = plot_func(
    %         this_axes,
    %         this_time[ix_spot],
    %         this_data[ix_spot],
    %         symbol[0],
    %         markersize=markersize,
    %         markerfacecolor=markerfacecolor,
    %         label=label,
    %         color=color,
    %         zorder=zorder,
    %         linestyle="none",
    %     )
    %     datashaders.append({"time": this_time, "data": this_data, "ax": this_axes, "color": color})
else
    this_axes.XLimMode = 'auto';
    line = plot_func(...
        this_axes, ...
        this_time, ...
        this_data, ...
        symbol, ...
        MarkerSize=markersize, ...
        MarkerFaceColor=markerfacecolor, ...
        DisplayName=label, ...
        Color=color ...
        ...ZOrder=zorder ...
    );
end