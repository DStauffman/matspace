classdef test_show_zero_ylim < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the show_zero_ylim function with the following cases:
    %     No change
    %     All positive
    %     All negative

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
        function test_no_change(self)
            plot(self.ax, [1 5 10], [200 -150 240], '.-');
            exp = ylim(self.ax);
            matspace.plotting.show_zero_ylim(self.ax);
            self.verifyEqual(ylim(self.ax), exp);
        end

        function test_all_positive(self)
            plot(self.ax, [1 5 10], [200 250 240], '.-');
            ylim(self.ax, [190 260]);
            matspace.plotting.show_zero_ylim(self.ax);
            self.verifyEqual(ylim(self.ax), [0 260]);
        end

        function test_all_negative(self)
            plot(self.ax, [1 5 10], [-200 -250 -240], '.-');
            ylim(self.ax, [-260 -190]);
            matspace.plotting.show_zero_ylim(self.ax);
            self.verifyEqual(ylim(self.ax), [-260 0]);
        end
    end
end