function [fig_hand, err] = plot_attitude(kf1, kf2, varargin)

% PLOT_ATTITUDE  plots the attitude quaternion histories, and the differences between them.
%
% Input:
%     kf1 .... : (struct) Kalman filter output, with fields name, time and att, or empty
%     kf2 .... : (struct) second filter output for potential comparison, or empty
%     varargin : (char, value) pairs for other options, from:
%         Opts ......... : (class) plotting options, see Opts.m for more information
%         Truth ........ : (struct) filter output that is considered truth, not yet implemented
%         SkipSetupPlots : (scalar) true/false flag to skip the setup_plots step, default is false [bool]
%         Fields ....... : (dictionary) fields to plot and their descriptions, default is att and Attitude Quaternion
%         LogLevel ..... : (scalar) level for how much status information to display, default is 10 [num]
%         NameOne ...... : (row) name for the first filter, default is from kf1, then from Opts [char]
%         NameTwo ...... : (row) name for the second filter, default is from kf2, then from Opts [char]
%         Any additional arguments override the values in Opts or are passed to make_quaternion_plot
%
% Output:
%     fig_hand : (1xN) figure handles
%     err .... : (struct) numerical outputs of the comparison for each field
%
% Prototype:
%     q1 = matspace.quaternions.quat_norm([0.1; -0.2; 0.3; 0.4]);
%     dq = matspace.quaternions.quat_from_euler(1e-6*[-300; 100; 200], [3; 1; 2]);
%     q2 = matspace.quaternions.quat_mult(dq, q1);
%
%     kf1      = [];  % Kf();
%     kf1.name = 'KF1';
%     kf1.time = 0:10;
%     kf1.att  = repmat(q1, [1 length(kf1.time)]);
%
%     kf2      = [];  % Kf();
%     kf2.name = 'KF2';
%     kf2.time = 2:12;
%     kf2.att  = repmat(q2, [1 length(kf2.time)]);
%     kf2.att(4, 5) = kf2.att(4, 5) + 50e-6;
%     kf2.att = matspace.quaternions.quat_norm(kf2.att);
%
%     opts = matspace.plotting.Opts();
%     opts.case_name = 'test_plot';
%     opts.quat_comp = true;
%     opts.sub_plots = true;
%
%     fig_hand = matspace.plotting.gnds.plot_attitude(kf1, kf2, opts=opts);
%
%     % Close plots
%     close(fig_hand);
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2026.
%     2.  Updated in December 2026 to correctly use all the options that override the ones in Opts.
%     3.  Updated by David C. Stauffer in December 2026 to allow empty inputs, or ones that are missing the field.

%% Imports
import matspace.plotting.make_quaternion_plot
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
addParameter(p, 'Fields', '', @fun_is_dict);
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

% check optional inputs
no_data = isempty(kf1) && isempty(kf2);
if isempty(kf1)
    kf1 = struct('time', []);
end
if isempty(kf2)
    kf2 = struct('time', []);
end
if isempty(fields)
    fields = dictionary('att', 'Attitude Quaternion');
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
[plot_comps,   unmatched] = kwargs_pop(unmatched, 'PlotComponents', this_opts.quat_comp);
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

% hard-coded defaults
[second_units, unmatched] = kwargs_pop(unmatched, 'SecondUnits', 'micro');

% initialize outputs
fig_hand = gobjects(1, 0);
err = [];
printed = false;

if ~isempty(truth)
    error('matspace:plotting:NotImplemented', 'Truth manipulations are not yet implemented.');
end

% call wrapper function for most of the details
all_keys = keys(fields);
for k = 1:length(all_keys)
    field = all_keys{k};
    description = fields(field);
    % print status
    if ~printed
        if log_level >= 4
            fprintf(1, 'Plotting %s plots ...', description);
        end
        printed = true;
    end
    % check for the field, which may only exist in one of the inputs
    if ~no_data && ~isfield(kf1, field) && ~isfield(kf2, field)
        error('matspace:plotting:MissingField', 'Neither input has a "%s" field.', field);
    end
    % make plots
    unmatched_args = namedargs2cell(unmatched);
    [out_figs, out_err] = make_quaternion_plot(...
        description, ...
        kf1.time, ...
        get_data(kf1, field), ...
        kf2.time, ...
        get_data(kf2, field), ...
        unmatched_args{:}, ...
        NameOne=name_one, ...
        NameTwo=name_two, ...
        TimeUnits=time_units, ...
        StartDate=start_date, ...
        RmsXmin=rms_xmin, ...
        RmsXmax=rms_xmax, ...
        DispXmin=disp_xmin, ...
        DispXmax=disp_xmax, ...
        MakeSubplots=sub_plots, ...
        PlotComponents=plot_comps, ...
        SingleLines=single_lines, ...
        FigVisible=fig_visible, ...
        UseMean=use_mean, ...
        LabelVertLines=lab_vert, ...
        PlotZero=plot_zero, ...
        ShowRms=show_rms, ...
        LegendLoc=legend_loc, ...
        ShowExtra=show_extra, ...
        SecondUnits=second_units, ...
        LogLevel=log_level);
    fig_hand = [fig_hand, out_figs]; %#ok<AGROW>
    err.(field) = out_err;
end

% Setup plots
if ~skip_setup_plots && ~isempty(fig_hand)
    setup_plots(fig_hand, this_opts);
end
if printed && log_level >= 4
    fprintf(1, '... done.\n');
end


%% Subfunctions - get_data
function [data] = get_data(kf, field)

% GET_DATA  gets the data for the given field, or empty if the filter doesn't have it.

if isfield(kf, field)
    data = kf.(field);
else
    data = [];
end