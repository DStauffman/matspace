classdef test_disp_xlimits < matlab.unittest.TestCase

    % Tests the disp_xlimits function with the following cases:
    %     Normal use
    %     Null action
    %     Only xmin
    %     Only xmax
    %     Limits wider than the data
    %     Limits that don't include any data
    %     Multiple figures
    %     Infinite and NaN/NaT limits
    %     Datetimes
    %     Limits that are a different type than the axis

    properties
        fig,
        ax,
        xmin,
        xmax,
        date_zero,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = figure(Visible='off');
            self.xmin = 2;
            self.xmax = 5;
            self.date_zero = datetime(2026, 1, 15, 9, 0, 0);
            x = 0:0.1:10;
            y = sin(x);
            self.ax = axes(self.fig);
            plot(self.ax, x, y);
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods
        function plot_dates(self)
            plot(self.ax, self.date_zero + seconds(0:0.1:10), sin(0:0.1:10));
            xlim(self.ax, self.date_zero + seconds([0, 10]));
        end
    end

    methods (Test)
        function test_normal(self)
            matspace.plotting.disp_xlimits(self.fig, xmin=self.xmin, xmax=self.xmax);
            self.verifyEqual(xlim(self.ax), [2, 5]);
        end

        function test_axes(self)
            matspace.plotting.disp_xlimits(self.ax, xmin=self.xmin, xmax=self.xmax);
            self.verifyEqual(xlim(self.ax), [2, 5]);
        end

        function test_null_action(self)
            matspace.plotting.disp_xlimits(self.fig);
            self.verifyEqual(xlim(self.ax), [0, 10]);
        end

        function test_just_xmin(self)
            matspace.plotting.disp_xlimits(self.fig, xmin=self.xmin);
            self.verifyEqual(xlim(self.ax), [2, 10]);
        end

        function test_just_xmax(self)
            matspace.plotting.disp_xlimits(self.fig, xmax=self.xmax);
            self.verifyEqual(xlim(self.ax), [0, 5]);
        end

        function test_wider_than_data(self)
            matspace.plotting.disp_xlimits(self.fig, xmin=-5, xmax=20);
            self.verifyEqual(xlim(self.ax), [0, 10]);
        end

        function test_no_data_in_limits(self)
            func = @() matspace.plotting.disp_xlimits(self.fig, xmin=20);
            self.verifyWarning(func, 'matspace:plotting:BadDispLimits');
            self.verifyEqual(xlim(self.ax), [0, 10]);
            func = @() matspace.plotting.disp_xlimits(self.fig, xmax=-5);
            self.verifyWarning(func, 'matspace:plotting:BadDispLimits');
            self.verifyEqual(xlim(self.ax), [0, 10]);
        end

        function test_multiple_figs(self)
            fig2 = figure(Visible='off');
            self.addTeardown(@() close(fig2));
            ax2 = gobjects(1, 3);
            for i = 1:3
                ax2(i) = subplot(3, 1, i, Parent=fig2);
                plot(ax2(i), 0:10, 0:10);
            end
            matspace.plotting.disp_xlimits([self.fig, fig2, self.fig], xmin=self.xmin, xmax=self.xmax);
            for this_axes = [self.ax, ax2]
                self.verifyEqual(xlim(this_axes), [2, 5]);
            end
        end

        function test_inf(self)
            matspace.plotting.disp_xlimits(self.fig, xmin=-inf);
            matspace.plotting.disp_xlimits(self.fig, xmax=inf);
            self.verifyEqual(xlim(self.ax), [0, 10]);
        end

        function test_nan(self)
            matspace.plotting.disp_xlimits(self.fig, xmin=nan, xmax=self.xmax);
            self.verifyEqual(xlim(self.ax), [0, 5]);
        end

        function test_nat(self)
            matspace.plotting.disp_xlimits(self.fig, xmin=NaT, xmax=self.xmax);
            self.verifyEqual(xlim(self.ax), [0, 5]);
            matspace.plotting.disp_xlimits(self.fig, xmax=NaT, xmin=self.xmin);
            self.verifyEqual(xlim(self.ax), [2, 5]);
        end

        function test_datetime(self)
            self.plot_dates();
            matspace.plotting.disp_xlimits(self.fig, xmin=inf, xmax=self.date_zero + seconds(5));
            self.verifyEqual(xlim(self.ax), self.date_zero + seconds([0, 5]));
        end

        function test_mixed_types(self)
            % limits that can't be compared to the axis are skipped
            matspace.plotting.disp_xlimits(self.fig, xmin=self.date_zero, xmax=self.xmax);
            self.verifyEqual(xlim(self.ax), [0, 5]);
            self.plot_dates();
            matspace.plotting.disp_xlimits(self.fig, xmin=self.xmin, xmax=self.date_zero + seconds(5));
            self.verifyEqual(xlim(self.ax), self.date_zero + seconds([0, 5]));
        end

        function test_bad_figure(self)
            self.verifyError(@() matspace.plotting.disp_xlimits(groot, xmin=1), 'matspace:plotting:BadFigure');
        end
    end
end