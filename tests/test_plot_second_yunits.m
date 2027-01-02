classdef test_plot_second_yunits < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the plot_second_yunits function with the following cases:
    %     Nominal

    properties
        fig,
        ax,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = matspace.plotting.private.new_figure(Name='Figure Title', Visible='off', Theme='light');
            self.ax = axes(self.fig);
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_nominal(self)
            plot(self.ax, [1 5 10], [1e-6 3e-6 2.5e-6], '.-');
            ylabel(self.ax, 'Value [rad]');
            ylims = ylim(self.ax);
            matspace.plotting.plot_second_yunits(self.ax, 'Value [\murad]', 1e6);
            self.verifyEqual(self.ax.YAxis(1).Label.String, 'Value [rad]');
            self.verifyEqual(self.ax.YAxis(2).Label.String, 'Value [\murad]');
            self.verifyEqual(self.ax.YAxis(1).Limits, ylims);
            self.verifyEqual(self.ax.YAxis(2).Limits, 1e6 * ylims, RelTol=1e-14);
        end
    end
end