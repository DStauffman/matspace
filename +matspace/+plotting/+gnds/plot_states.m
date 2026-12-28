function [fig_hand, err] = plot_states(kf1, kf2, varargin)

% PLOT_STATES  plots the Kalman filter state histories.
%
% Input:
%     kf1 .... : (struct) Kalman filter output, with fields name, time, state and active, may be empty
%     kf2 .... : (struct) second filter output for potential comparison, may be empty
%     varargin : (char, value) pairs for other options, from:
%         Opts ......... : (class) plotting options, see Opts.m for more information
%         Truth ........ : (struct) filter output that is considered truth, not yet implemented
%         SkipSetupPlots : (scalar) true/false flag to skip the setup_plots step, default is false [bool]
%         Groups ....... : (1xN) cell array of the state numbers to put on each plot, default is one plot per state
%         Fields ....... : (dictionary) fields to plot and their descriptions, default is state and State Estimates
%         LogLevel ..... : (scalar) level for how much status information to display, default is 10 [num]
%         NameOne ...... : (row) name for the first filter, default is from kf1, then from Opts [char]
%         NameTwo ...... : (row) name for the second filter, default is from kf2, then from Opts [char]
%         Any additional arguments override the values in Opts or are passed to plot_covariance
%
% Output:
%     fig_hand : (1xN) figure handles
%     err .... : (struct) dictionary for each field, with the numerical outputs of the comparison for each group
%
% Prototype:
%     num_points = 11;
%     num_states = 6;
%
%     kf1        = [];  % Kf();
%     kf1.name   = 'KF1';
%     kf1.time   = 0:10;
%     kf1.state   = 1e-6 * ones(num_states, num_points);
%     kf1.active = [1, 2, 3, 4, 8, 12];
%
%     kf2        = [];  % Kf();
%     kf2.name   = 'KF2';
%     kf2.time   = kf1.time;
%     kf2.state  = kf1.state + 1e-9 * rand(size(kf1.state));
%     kf2.active = kf1.active;
%
%     opts = matspace.plotting.Opts();
%     opts.case_name = 'test_plot';
%     opts.sub_plots = true;
%
%     fig_hand = matspace.plotting.gnds.plot_states(kf1, kf2, opts=opts);
%
%     % Close plots
%     close(fig_hand);
%
% Change Log:
%     1.  Written by David C. Stauffer in February 2026.

%% Imports
import matspace.plotting.Opts
import matspace.plotting.gnds.plot_covariance
import matspace.plotting.private.fun_is_bool
import matspace.plotting.private.fun_is_dict
import matspace.plotting.private.fun_is_gnd
import matspace.plotting.private.fun_is_groups
import matspace.plotting.private.fun_is_opts

%% Parser
% Argument parser
p = inputParser;
p.KeepUnmatched = true;
addRequired(p, 'Kf1', @fun_is_gnd);
addRequired(p, 'Kf2', @fun_is_gnd);
addParameter(p, 'Opts', Opts(), @fun_is_opts);
addParameter(p, 'Truth', [], @fun_is_gnd);
addParameter(p, 'SkipSetupPlots', false, @fun_is_bool);
addParameter(p, 'Groups', [], @fun_is_groups);
addParameter(p, 'Fields', '', @fun_is_dict);
% do parse
parse(p, kf1, kf2, varargin{:});
% create some convenient aliases
opts             = p.Results.Opts;
truth            = p.Results.Truth;
skip_setup_plots = p.Results.SkipSetupPlots;
groups           = p.Results.Groups;
fields           = p.Results.Fields;
unmatched        = p.Unmatched;

% check optional inputs
if isempty(fields)
    fields = dictionary('state', 'State Estimates');
end
unmatched_args = namedargs2cell(unmatched);
[fig_hand, err] = plot_covariance(...
    kf1, ...
    kf2, ...
    unmatched_args{:}, ...
    Truth=truth, ...
    Opts=opts, ...
    SkipSetupPlots=skip_setup_plots, ...
    Groups=groups, ...
    Fields=fields);