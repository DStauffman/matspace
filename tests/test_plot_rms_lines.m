classdef test_plot_rms_lines < matlab.unittest.TestCase

    % Tests the plot_rms_lines function with the following cases:
    %     Nominal
    %     Not in the legend
    %     Hold state
    %     Bad number of inputs

    properties
        fig,
        ax,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = figure(Visible='off');
            self.ax = axes(self.fig);
            plot(self.ax, 1:10, 1:10, DisplayName='Data');
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_nominal(self)
            matspace.plotting.plot_rms_lines(self.ax, [2 5], [1 10]);
            lines = flipud(findobj(self.ax, Type='line'));
            self.assertLength(lines, 3);
            self.verifyEqual({lines.DisplayName}, {'Data', 'RMS Start Time', 'RMS Stop Time'});
            self.verifyEqual(lines(2).XData, [2 2]);
            self.verifyEqual(lines(3).XData, [5 5]);
            self.verifyEqual(lines(2).YData, [1 10]);
            self.verifyEqual(lines(3).YData, [1 10]);
            self.verifyEqual(lines(2).Color, [1 0.75 0]);
            self.verifyEqual(lines(3).Color, [0.75 0.75 1]);
            leg = legend(self.ax, 'show');
            self.verifyEqual(leg.String, {'Data', 'RMS Start Time', 'RMS Stop Time'});
        end

        function test_no_legend(self)
            matspace.plotting.plot_rms_lines(self.ax, [2 5], [1 10], false);
            self.verifyLength(findobj(self.ax, Type='line'), 3);
            leg = legend(self.ax, 'show');
            self.verifyEqual(leg.String, {'Data'});
        end

        function test_hold_state(self)
            matspace.plotting.plot_rms_lines(self.ax, [2 5], [1 10]);
            self.verifyFalse(ishold(self.ax));
            hold(self.ax, 'on');
            matspace.plotting.plot_rms_lines(self.ax, [2 5], [1 10]);
            self.verifyTrue(ishold(self.ax));
        end

        function test_bad_inputs(self)
            self.verifyError(@() matspace.plotting.plot_rms_lines(self.ax, [2 5]), 'matspace:UnexpectedNargin');
        end
    end
end