classdef test_save_zoomed_version < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the save_zoomed_version function with the following cases:
    %     No change
    %     Nominal
    %     Two Y axes
    %     Two Y axes starting from zero
    %     Limits that cannot be scaled (error)
    %     Bad size (error)
    %     Without a display
    %     Saving

    properties
        fig,
        ax,
        opts,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = matspace.plotting.private.new_figure(Name='Figure Title', Visible='off', Theme='light');
            self.ax = axes(self.fig);
            plot(self.ax, 0:0.1:10, 4.5*sin(0:0.1:10));
            title(self.ax, 'X vs Y');
            ylim(self.ax, [-5 5]);
            self.opts = matspace.plotting.Opts();
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods
        function add_right_axis(self, limits)
            yyaxis(self.ax, 'right');
            ylim(self.ax, limits);
            yyaxis(self.ax, 'left');
        end
    end

    methods (Test)
        function test_no_change(self)
            matspace.plotting.save_zoomed_version(self.fig, self.ax, [], Opts=self.opts);
            self.verifyEqual(ylim(self.ax), [-5 5]);
        end

        function test_nominal(self)
            matspace.plotting.save_zoomed_version(self.fig, self.ax, [-0.2 0.2], Opts=self.opts);
            self.verifyEqual(ylim(self.ax), [-0.2 0.2]);
        end

        function test_dual_axis(self)
            self.add_right_axis([-5000 5000]);
            matspace.plotting.save_zoomed_version(self.fig, self.ax, [-50 50], Opts=self.opts);
            self.verifyEqual(self.ax.YAxis(1).Limits, [-50 50]);
            self.verifyEqual(self.ax.YAxis(2).Limits, [-50000 50000]);
        end

        function test_dual_zero_axis(self)
            ylim(self.ax, [0 5]);
            self.add_right_axis([0 1]);
            matspace.plotting.save_zoomed_version(self.fig, self.ax, [-1 1], Opts=self.opts);
            self.verifyEqual(self.ax.YAxis(1).Limits, [-1 1]);
            self.verifyEqual(self.ax.YAxis(2).Limits, [-0.2 0.2], AbsTol=1e-14);
        end

        function test_bad_limits(self)
            ylim(self.ax, [0 5]);
            self.add_right_axis([-1 0]);
            self.verifyError(@() matspace.plotting.save_zoomed_version(self.fig, self.ax, [-1 1], Opts=self.opts), 'matspace:plotting:BadLimits');
        end

        function test_bad_size(self)
            self.verifyError(@() matspace.plotting.save_zoomed_version(self.fig, self.ax, [1 2 3]), ...
                'matspace:plotting:BadLimits');
        end

        function test_no_display(self)
            matspace.plotting.save_zoomed_version(self.fig, self.ax, [-0.2 0.2], UseDisplay=false);
            self.verifyEqual(self.ax.Title.String, 'X vs Y (Zoomed)');
            self.verifyEqual(self.fig.Name, 'Figure Title');
        end

        function test_saving(self)
            folder = self.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            self.opts.save_plot = true;
            self.opts.save_path = folder.Folder;
            matspace.plotting.save_zoomed_version(self.fig, self.ax, [-0.2 0.2], Opts=self.opts);
            self.verifyEqual(self.fig.Name, 'Figure Title (Zoomed)');
            self.verifyTrue(isfile(fullfile(folder.Folder, 'Figure Title (Zoomed).png')));
        end
    end
end