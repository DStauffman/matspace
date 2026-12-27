function [fig_hand, err] = plot_velocity(kf1, kf2, varargin)

% PLOT_VELOCITY  plots the velocity histories, and the differences between them.
%
% Input:
%     kf1 ...... : (struct) Kalman filter output, with fields name, time and vel, may be empty
%     kf2 ...... : (struct) second filter output for potential comparison, may be empty
%     varargin . : (char, value) pairs for other options, see plot_position for the full list
%         Fields : (dictionary) fields to plot and their descriptions, default is vel and Velocity
%
% Output:
%     fig_hand . : (1xN) figure handles [num]
%     err ...... : (struct) numerical outputs of the comparison for each field
%
% Prototype:
%     kf1      = [];
%     kf1.name = 'KF1';
%     kf1.time = 0:10;
%     kf1.vel  = 1e3 * rand(3, 11);
%
%     kf2      = [];
%     kf2.name = 'KF2';
%     kf2.time = 2:12;
%     kf2.vel  = kf1.vel(:, [3:11, 1, 2]) - 100;
%
%     opts = matspace.plotting.Opts();
%     opts.case_name = 'test_plot';
%
%     fig_hand = matspace.plotting.gnds.plot_velocity(kf1, kf2, Opts=opts);
%
%     % Close plots
%     close(fig_hand);
%
% See Also:
%     matspace.plotting.gnds.plot_position
%
% Change Log:
%     1.  Translated into Matlab from the dstauffman Python library in December 2026.

%% Imports
import matspace.plotting.gnds.plot_position
import matspace.plotting.private.fun_is_dict
import matspace.plotting.private.fun_is_gnd

%% Parser
% Argument parser, everything except the fields is checked by plot_position
p = inputParser;
p.KeepUnmatched = true;
addRequired(p, 'Kf1', @fun_is_gnd);
addRequired(p, 'Kf2', @fun_is_gnd);
addParameter(p, 'Fields', dictionary('vel', 'Velocity'), @fun_is_dict);
parse(p, kf1, kf2, varargin{:});
unmatched_args = namedargs2cell(p.Unmatched);

%% Plots
[fig_hand, err] = plot_position(kf1, kf2, unmatched_args{:}, Fields=p.Results.Fields);
