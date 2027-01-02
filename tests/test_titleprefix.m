classdef test_titleprefix < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the titleprefix function with the following cases:
    %     Normal use
    %     Null prefix
    %     Multiple figures

    properties
        fig,
        ax,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = matspace.plotting.private.new_figure(Name='Figure Title', Visible='off', Theme='light');
            self.ax = axes(self.fig);
            plot(self.ax, 0:0.1:10, sin(0:0.1:10));
            title(self.ax, 'X vs Y');
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_normal(self)
            matspace.plotting.titleprefix(self.fig, 'Prefix ');
            self.verifyEqual(self.fig.Name, 'Prefix Figure Title');
            self.verifyEqual(self.ax.Title.String, 'Prefix X vs Y');
        end

        function test_null_prefix(self)
            matspace.plotting.titleprefix(self.fig, '');
            self.verifyEqual(self.fig.Name, 'Figure Title');
            self.verifyEqual(self.ax.Title.String, 'X vs Y');
        end

        function test_multiple_figs(self)
            self.fig(2) = figure(Name='Second Title', Visible='off');
            title(axes(self.fig(2)), 'Second');
            matspace.plotting.titleprefix(self.fig, 'Prefix ');
            self.verifyEqual({self.fig.Name}, {'Prefix Figure Title', 'Prefix Second Title'});
            self.verifyEqual(self.fig(2).CurrentAxes.Title.String, 'Prefix Second');
        end
    end
end