classdef test_plot_vert_lines < matlab.unittest.TestCase

    % Tests the plot_vert_lines function with the following cases:
    %     Nominal
    %     Not in the legend
    %     Multiple lines
    %     Hold state

    properties
        fig,
        ax,
        x,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = matspace.plotting.private.new_figure(Name='Data', Visible='off', Theme='light');
            self.ax = axes(self.fig);
            plot(self.ax, 0:9, 0:9, DisplayName="Data");
            self.x = [2, 5];
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods
        function check_lines(self, x, colors, legend_text)
            % checks the lines that were added to the plot and what is in the legend
            lines = flipud(findobj(self.ax, Type='constantline'));
            self.assertLength(lines, length(x));
            for i = 1:length(x)
                self.verifyEqual(lines(i).InterceptAxis, 'x');
                self.verifyEqual(lines(i).Value, x(i));
                self.verifyEqual(lines(i).Color, colors(i, :));
                self.verifyEqual(lines(i).LineStyle, '--');
            end
            leg = legend(self.ax, 'show');
            self.verifyEqual(leg.String, legend_text);
        end
    end

    methods (Test)
        function test_nominal(self)
            matspace.plotting.plot_vert_lines(self.ax, self.x);
            self.check_lines(self.x, [1 0.75 0; 0.75 0.75 1], {'Data', 'RMS Start Time', 'RMS Stop Time'});
        end

        function test_no_legend(self)
            matspace.plotting.plot_vert_lines(self.ax, self.x, ShowInLegend=false);
            self.check_lines(self.x, [1 0.75 0; 0.75 0.75 1], {'Data'});
        end

        function test_multiple_lines(self)
            labels = ["Line 1", "Line 2", "Line 3", "Line 4"];
            colormap = [1 0 0; 0 1 0; 0 0 1; 0 0 0];
            matspace.plotting.plot_vert_lines(self.ax, [1, 2.5, 3.5, 8], ShowInLegend=true, Labels=labels, ColorMap=colormap);
            self.check_lines([1, 2.5, 3.5, 8], colormap, {'Data', 'Line 1', 'Line 2', 'Line 3', 'Line 4'});
        end

        function test_multiple_unlabeled(self)
            % the colors repeat when there are more lines
            matspace.plotting.plot_vert_lines(self.ax, 0.5:6.5, ShowInLegend=false);
            colors = repmat([1 0.75 0; 0.75 0.75 1], 4, 1);
            self.check_lines(0.5:6.5, colors(1:7, :), {'Data'});
        end

        function test_hold_state(self)
            matspace.plotting.plot_vert_lines(self.ax, self.x);
            self.verifyFalse(ishold(self.ax));
            hold(self.ax, 'on');
            matspace.plotting.plot_vert_lines(self.ax, self.x);
            self.verifyTrue(ishold(self.ax));
        end
    end
end