function [fig_hand, err] = plot_position(kf1, kf2, varargin)

% PLOT_POSITION  plots the position histories, and the differences between them.
%
% Input:
%     kf1 ...... : (struct) Kalman filter output, with fields name, time and pos, may be empty
%     kf2 ...... : (struct) second filter output for potential comparison, may be empty
%     varargin . : (char, value) pairs for other options, from:
%         Opts ......... : (class) plotting options, see Opts.m for more information
%         Truth ........ : (struct) filter output that is considered truth, not yet implemented
%         SkipSetupPlots : (scalar) true/false flag to skip the setup_plots step [bool]
%         Fields ....... : (dictionary) fields to plot and their descriptions, default is pos and Position
%         LogLevel ..... : (scalar) level for how much status information to display [num]
%         NameOne ...... : (row) name for the first filter, default is from kf1, then from Opts [char]
%         NameTwo ...... : (row) name for the second filter, default is from kf2, then from Opts [char]
%         Any additional arguments override the values in Opts or are passed to make_difference_plot
%
% Output:
%     fig_hand . : (1xN) figure handles [num]
%     err ...... : (struct) numerical outputs of the comparison for each field
%
% Prototype:
%     kf1      = [];
%     kf1.name = 'KF1';
%     kf1.time = 0:10;
%     kf1.pos  = 1e6 * rand(3, 11);
%
%     kf2      = [];
%     kf2.name = 'KF2';
%     kf2.time = 2:12;
%     kf2.pos  = kf1.pos(:, [3:11, 1, 2]) - 1e5;
%
%     opts = matspace.plotting.Opts();
%     opts.case_name = 'test_plot';
%
%     fig_hand = matspace.plotting.gnds.plot_position(kf1, kf2, Opts=opts);
%
%     % Close plots
%     close(fig_hand);
%
% See Also:
%     matspace.plotting.gnds.plot_velocity, matspace.plotting.gnds.plot_attitude,
%     matspace.plotting.make_difference_plot
%
% Change Log:
%     1.  Translated into Matlab from the dstauffman Python library in December 2026.
%     2.  Updated by David C. Stauffer in January 2027 to use the default units for each field.

%% Imports
import matspace.plotting.colors.get_nondeg_colorlists
import matspace.plotting.make_difference_plot
import matspace.plotting.Opts
import matspace.plotting.private.fun_is_bool
import matspace.plotting.private.fun_is_dict
import matspace.plotting.private.fun_is_gnd
import matspace.plotting.private.fun_is_log_level
import matspace.plotting.private.fun_is_opts
import matspace.plotting.private.kwargs_pop
import matspace.plotting.setup_plots

%% Parser
% Argument parser
p = inputParser;
p.KeepUnmatched = true;
addRequired(p, 'Kf1', @fun_is_gnd);
addRequired(p, 'Kf2', @fun_is_gnd);
addParameter(p, 'Opts', Opts(), @fun_is_opts);
addParameter(p, 'Truth', [], @fun_is_gnd);
addParameter(p, 'SkipSetupPlots', false, @fun_is_bool);
addParameter(p, 'Fields', dictionary('pos', 'Position'), @fun_is_dict);
addParameter(p, 'LogLevel', 10, @fun_is_log_level);
% do parse
parse(p, kf1, kf2, varargin{:});
% create some convenient aliases
opts             = p.Results.Opts;
truth            = p.Results.Truth;
skip_setup_plots = p.Results.SkipSetupPlots;
fields           = p.Results.Fields;
log_level        = p.Results.LogLevel;
unmatched        = p.Unmatched;

if ~isempty(truth)
    error('matspace:plotting:NotImplemented', 'Truth manipulations are not yet implemented.');
end

% check optional inputs
if isempty(kf1)
    kf1 = struct('time', []);
end
if isempty(kf2)
    kf2 = struct('time', []);
end

% determine if converting units
is_date_1 = isdatetime(kf1.time);
is_date_2 = isdatetime(kf2.time);
is_date_o = strcmp(opts.time_unit, "datetime");

% make local copy of opts that can be modified without changing the original
this_opts = Opts(opts);
% allow opts to convert as necessary
if is_date_1 || (is_date_2 && ~is_date_o)
    this_opts = this_opts.convert_dates('datetime');
elseif is_date_o && ~is_date_1 && ~is_date_2
    this_opts = this_opts.convert_dates('sec');
end
% opts overrides
[this_opts.case_name, unmatched] = kwargs_pop(unmatched, 'CaseName', this_opts.case_name);
[this_opts.save_plot, unmatched] = kwargs_pop(unmatched, 'SavePlot', this_opts.save_plot);
[this_opts.save_path, unmatched] = kwargs_pop(unmatched, 'SavePath', this_opts.save_path);
[this_opts.classify,  unmatched] = kwargs_pop(unmatched, 'Classify', this_opts.classify);

% alias opts
[time_units,   unmatched] = kwargs_pop(unmatched, 'TimeUnits', this_opts.time_base);
[start_date,   unmatched] = kwargs_pop(unmatched, 'StartDate', this_opts.get_date_zero_str());
[rms_xmin,     unmatched] = kwargs_pop(unmatched, 'RmsXmin', this_opts.rms_xmin);
[rms_xmax,     unmatched] = kwargs_pop(unmatched, 'RmsXmax', this_opts.rms_xmax);
[disp_xmin,    unmatched] = kwargs_pop(unmatched, 'DispXmin', this_opts.disp_xmin);
[disp_xmax,    unmatched] = kwargs_pop(unmatched, 'DispXmax', this_opts.disp_xmax);
[sub_plots,    unmatched] = kwargs_pop(unmatched, 'MakeSubplots', this_opts.sub_plots);
[single_lines, unmatched] = kwargs_pop(unmatched, 'SingleLines', this_opts.sing_line);
[use_mean,     unmatched] = kwargs_pop(unmatched, 'UseMean', this_opts.use_mean);
[lab_vert,     unmatched] = kwargs_pop(unmatched, 'LabelVertLines', this_opts.lab_vert);
[plot_zero,    unmatched] = kwargs_pop(unmatched, 'PlotZero', this_opts.show_zero);
[show_rms,     unmatched] = kwargs_pop(unmatched, 'ShowRms', this_opts.show_rms);
[legend_loc,   unmatched] = kwargs_pop(unmatched, 'LegendLoc', this_opts.leg_spot);
[show_extra,   unmatched] = kwargs_pop(unmatched, 'ShowExtra', this_opts.show_xtra);
[fig_visible,  unmatched] = kwargs_pop(unmatched, 'FigVisible', this_opts.show_plot);
[name_one,     unmatched] = kwargs_pop(unmatched, 'NameOne', '');
[name_two,     unmatched] = kwargs_pop(unmatched, 'NameTwo', '');
[name_one, name_two] = this_opts.get_name_one_and_two(NameOne=name_one, NameTwo=name_two, Kf1=kf1, Kf2=kf2);

% determine if using the given units for everything, otherwise they depend on the field
all_keys = keys(fields);
given_units = isfield(unmatched, 'Units');
[elements,     unmatched] = kwargs_pop(unmatched, 'Elements', ["x", "y", "z"]);
[units,        unmatched] = kwargs_pop(unmatched, 'Units', '');
[second_units, unmatched] = kwargs_pop(unmatched, 'SecondUnits', 'kilo');
[color_map,    unmatched] = kwargs_pop(unmatched, 'ColorMap', get_nondeg_colorlists(length(elements)));
unmatched_args = namedargs2cell(unmatched);

% initialize outputs
fig_hand = gobjects(1, 0);
err = struct();

%% Plots
% call wrapper function for most of the details
for k = 1:length(all_keys)
    field = all_keys{k};
    description = fields(field);
    if ~given_units
        switch field
            case 'pos'
                units = 'm';
            case 'vel'
                units = 'm/s';
            otherwise
                units = '';
        end
    end
    % print status
    if log_level >= 4
        fprintf(1, 'Plotting %s plots ...\n', description);
    end
    % make plots
    [out_figs, out_err] = make_difference_plot(...
        description, ...
        kf1.time, ...
        get_data(kf1, field), ...
        kf2.time, ...
        get_data(kf2, field), ...
        unmatched_args{:}, ...
        NameOne=name_one, ...
        NameTwo=name_two, ...
        Elements=elements, ...
        Units=units, ...
        TimeUnits=time_units, ...
        StartDate=start_date, ...
        RmsXmin=rms_xmin, ...
        RmsXmax=rms_xmax, ...
        DispXmin=disp_xmin, ...
        DispXmax=disp_xmax, ...
        MakeSubplots=sub_plots, ...
        SingleLines=single_lines, ...
        ColorMap=color_map, ...
        UseMean=use_mean, ...
        LabelVertLines=lab_vert, ...
        PlotZero=plot_zero, ...
        ShowRms=show_rms, ...
        LegendLoc=legend_loc, ...
        ShowExtra=show_extra, ...
        SecondUnits=second_units, ...
        FigVisible=fig_visible, ...
        LogLevel=log_level);
    fig_hand = [fig_hand, out_figs]; %#ok<AGROW>
    err.(field) = out_err;
    if log_level >= 4
        fprintf(1, '... done.\n');
    end
end

% Setup plots
if ~skip_setup_plots && ~isempty(fig_hand)
    setup_plots(fig_hand, this_opts);
end


%% Subfunctions - get_data
function [data] = get_data(kf, field)

% GET_DATA  gets the data for the given field, or empty if the filter doesn't have it.

if isfield(kf, field)
    data = kf.(field);
else
    data = [];
end