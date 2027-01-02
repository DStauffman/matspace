classdef test_plot_zoh < matlab.unittest.TestCase

    % Tests the plot_zoh function with the following cases:
    %     Nominal
    %     All NaNs
    %     Categories
    %     Used by make_time_plot
    %     Used by make_difference_plot

    properties
        fig,
        ax,
        time,
        data,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig  = figure(Visible='off');
            self.ax   = axes(self.fig);
            self.time = 0:3;
            self.data = [1 nan 3 2];
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_nominal(self)
            line = matspace.plotting.private.plot_zoh(self.ax, self.time, self.data, '.-', DisplayName='Test');
            self.verifyEqual(line.Type, 'stair');
            self.verifyEqual(line.Marker, '.');
            self.verifyEqual(line.DisplayName, 'Test');
            self.verifyEqual(line.YData, self.data);
        end

        function test_all_nans(self)
            line = matspace.plotting.private.plot_zoh(self.ax, self.time, nan(1, 4), '.-');
            self.verifyEmpty(line);
            self.verifyEmpty(self.ax.Children);
        end

        function test_categories(self)
            cats = categorical(["on", "off", "on", "on"]);
            line = matspace.plotting.private.plot_zoh(self.ax, self.time, cats, '-');
            self.verifyEqual(line.YData, cats);
        end

        function test_time_plot(self)
            self.fig = matspace.plotting.make_time_plot('Test', self.time, self.data, UseZoh=true, FigVisible=false);
            self.verifyLength(findall(self.fig, Type='stair'), 1);
            close(self.fig);
            self.fig = matspace.plotting.make_time_plot('Test', self.time, self.data, UseZoh=false, FigVisible=false);
            self.verifyEmpty(findall(self.fig, Type='stair'));
        end

        function test_difference_plot(self)
            self.fig = matspace.plotting.make_difference_plot('Test', self.time, self.data, self.time, 2*self.data, ...
                UseZoh=true, FigVisible=false);
            self.verifyGreaterThanOrEqual(length(findall(self.fig, Type='stair')), 3);
        end
    end
end