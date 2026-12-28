classdef test_plot_disp_limits < matlab.unittest.TestCase

    % Tests that the display limits in the options are applied to every axis of the plots, for:
    %     Times in seconds
    %     Dates

    properties (TestParameter)
        plot_type = {'time_history', 'bar_breakdown', 'categories', 'error_bar', 'time_difference', ...
            'quaternion', 'position', 'attitude', 'covariance'};
        sub_plots = {true, false};
        use_dates = {false, true};
    end

    properties
        fig_hand,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand = gobjects(1, 0);
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods (Test)
        function test_limits(self, plot_type, sub_plots, use_dates)
            import matspace.quaternions.qrot
            t = 0:10;
            limits = [2, 6];
            opts = matspace.plotting.Opts();
            opts.show_plot = false;
            opts.sub_plots = sub_plots;
            opts.date_zero = datetime(2020, 6, 1);
            opts.disp_xmin = limits(1);
            opts.disp_xmax = limits(2);
            time = t;
            time_units = 'sec';
            if use_dates
                time       = opts.date_zero + seconds(t);
                limits     = opts.date_zero + seconds(limits);
                opts       = opts.convert_dates('datetime');
                time_units = 'datetime';
            end
            data = [1; 2; 3] .* t;
            kf1 = struct(time=time, att=qrot(1, 0.01*t), pos=data, covar=data, active=1:3);
            kf2 = struct(time=time, att=qrot(1, 0.02*t), pos=2*data, covar=2*data, active=1:3);
            args = {'Opts', opts, 'FigVisible', false, 'LogLevel', 0};
            make_args = {'TimeUnits', time_units, 'DispXmin', limits(1), 'DispXmax', limits(2), 'FigVisible', false};
            switch plot_type
                case 'time_history'
                    figs = matspace.plotting.plot_time_history('Test', time, data, args{:});
                case 'bar_breakdown'
                    figs = matspace.plotting.plot_bar_breakdown('Test', time, data ./ max(1, sum(data, 1)), args{:});
                case 'categories'
                    figs = matspace.plotting.make_categories_plot('Test', time, data, mod(t, 2), ...
                        'MakeSubplots', sub_plots, make_args{:});
                case 'error_bar'
                    figs = matspace.plotting.make_error_bar_plot('Test', time, data, 0.1*data, 0.1*data, make_args{:});
                case 'time_difference'
                    figs = matspace.plotting.plot_time_difference('Test', time, data, time, 2*data, args{:});
                case 'quaternion'
                    figs = matspace.plotting.plot_quaternion('Test', time, kf1.att, time, kf2.att, args{:});
                case 'position'
                    figs = matspace.plotting.gnds.plot_position(kf1, kf2, args{:});
                case 'attitude'
                    figs = matspace.plotting.gnds.plot_attitude(kf1, kf2, args{:});
                case 'covariance'
                    figs = matspace.plotting.gnds.plot_covariance(kf1, kf2, args{:});
            end
            self.fig_hand = figs;
            all_axes = findobj(figs, 'Type', 'Axes');
            self.verifyNotEmpty(all_axes);
            for i = 1:length(all_axes)
                self.verifyEqual(all_axes(i).XLim, limits, sprintf('Axes %i of %i', i, length(all_axes)));
            end
        end
    end
end