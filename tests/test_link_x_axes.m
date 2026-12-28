classdef test_link_x_axes < matlab.unittest.TestCase

    % Tests the link_x_axes function with the following cases:
    %     Nominal
    %     Single figure
    %     Subplots

    properties
        figs,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.figs = gobjects(1, 3);
            for i = 1:3
                self.figs(i) = figure(Visible='off');
                plot(axes(self.figs(i)), 1:10*i, 1:10*i);
            end
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.figs);
        end
    end

    methods (Test)
        function test_nominal(self)
            matspace.plotting.link_x_axes(self.figs);
            ylim(self.figs(2).CurrentAxes, [0 20]);
            xlim(self.figs(1).CurrentAxes, [2 3]);
            ylim(self.figs(1).CurrentAxes, [-5 5]);
            for i = 1:3
                self.verifyEqual(xlim(self.figs(i).CurrentAxes), [2 3]);
            end
            % only the X axes are linked
            self.verifyEqual(ylim(self.figs(2).CurrentAxes), [0 20]);
            % and in both directions
            xlim(self.figs(3).CurrentAxes, [0 7]);
            self.verifyEqual(xlim(self.figs(1).CurrentAxes), [0 7]);
        end

        function test_single(self)
            matspace.plotting.link_x_axes(self.figs(1));
            matspace.plotting.link_x_axes([]);
            old_xlim = xlim(self.figs(2).CurrentAxes);
            xlim(self.figs(1).CurrentAxes, [2 3]);
            self.verifyEqual(xlim(self.figs(2).CurrentAxes), old_xlim);
        end

        function test_subplots(self)
            % only links the current axes in each figure
            clf(self.figs(1));
            ax1 = subplot(2, 1, 1, Parent=self.figs(1));
            ax2 = subplot(2, 1, 2, Parent=self.figs(1));
            plot(ax1, 1:10, 1:10);
            plot(ax2, 1:10, 1:10);
            self.figs(1).CurrentAxes = ax2;
            old_xlim = xlim(ax1);
            matspace.plotting.link_x_axes(self.figs(1:2));
            xlim(self.figs(2).CurrentAxes, [2 3]);
            self.verifyEqual(xlim(ax2), [2 3]);
            self.verifyEqual(xlim(ax1), old_xlim);
        end
    end
end