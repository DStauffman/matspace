classdef test_plot_date_conversions < matlab.unittest.TestCase

    % Tests that the comparison plots give the same answers for any mix of date and numeric times and options:
    %     Dates with options in seconds
    %     Dates with only the time unit specified
    %     Seconds with options in dates

    properties (TestParameter)
        plot_type = {'time_difference', 'quaternion', 'position', 'attitude', 'covariance'};
    end

    properties
        fig_hand,
        time,
        date,
        opts,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand       = gobjects(1, 0);
            self.time           = 0:10;
            self.opts           = matspace.plotting.Opts();
            self.opts.show_plot = false;
            self.opts.date_zero = datetime(2020, 6, 1);
            self.opts.rms_xmin  = 4;
            self.opts.rms_xmax  = 8;
            self.opts.disp_xmin = 2;
            self.date           = self.opts.date_zero + seconds(self.time);
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function err = make_plot(self, plot_type, time, opts)
            % Makes the desired plot with the given form of time and options
            import matspace.quaternions.qrot
            close(self.fig_hand);
            self.fig_hand = gobjects(1, 0);
            t = self.time;
            kf1 = struct(time=time, att=qrot(1, 0.01*t), pos=[1; 2; 3].*t, covar=[1; 2; 3].*t, active=1:3);
            kf2 = struct(time=time, att=qrot(1, 0.02*t), pos=[2; 3; 4].*t, covar=[2; 3; 4].*t, active=1:3);
            args = {'Opts', opts, 'FigVisible', false, 'LogLevel', 0};
            switch plot_type
                case 'time_difference'
                    [self.fig_hand, err] = matspace.plotting.plot_time_difference('Test', ...
                        time, kf1.pos, time, kf2.pos, args{:});
                case 'quaternion'
                    [self.fig_hand, err] = matspace.plotting.plot_quaternion('Test', ...
                        time, kf1.att, time, kf2.att, args{:});
                case 'position'
                    [self.fig_hand, err] = matspace.plotting.gnds.plot_position(kf1, kf2, args{:});
                    err = err.pos;
                case 'attitude'
                    [self.fig_hand, err] = matspace.plotting.gnds.plot_attitude(kf1, kf2, args{:});
                    err = err.att;
                case 'covariance'
                    [self.fig_hand, err] = matspace.plotting.gnds.plot_covariance(kf1, kf2, args{:});
                    err = err.covar{'Group 1'};
            end
        end
    end

    methods (Test)
        function test_conversions(self, plot_type)
            % everything in seconds
            exp = self.make_plot(plot_type, self.time, self.opts);
            % dates with options in seconds
            err = self.make_plot(plot_type, self.date, self.opts);
            self.verifyEqual(err, exp, AbsTol=1e-12);
            ax = findobj(self.fig_hand(1), 'Type', 'Axes');
            self.verifyEqual(ax(1).XLim(1), self.date(3));
            % dates with only the time unit specified
            opts = self.opts;
            opts.time_unit = 'datetime';
            err = self.make_plot(plot_type, self.date, opts);
            self.verifyEqual(err, exp, AbsTol=1e-12);
            % seconds with options in dates
            err = self.make_plot(plot_type, self.time, self.opts.convert_dates('datetime'));
            self.verifyEqual(err, exp, AbsTol=1e-12);
        end
    end
end
