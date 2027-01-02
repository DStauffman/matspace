classdef test_setup_plots < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the setup_plots function with the following cases:
    %     Prepend a title
    %     Do not prepend a title
    %     Not showing the plot
    %     Multiple figures
    %     Save the plot
    %     Show the plot link

    properties
        fig,
        ax,
        folder,
        opts,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = matspace.plotting.private.new_figure(Name='Figure Title', Visible='off', Theme='light');
            self.ax = axes(self.fig);
            plot(self.ax, 0:0.1:10, 4.5*sin(0:0.1:10));
            title(self.ax, 'X vs Y');
            ylim(self.ax, [-5 5]);
            folder = self.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            self.folder = folder.Folder;
            self.opts = matspace.plotting.Opts();
            self.opts.case_name = 'Testing';
            self.opts.save_path = self.folder;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_title(self)
            matspace.plotting.setup_plots(self.fig, self.opts);
            self.verifyEqual(self.fig.Name, 'Testing - Figure Title');
            self.verifyEmpty(dir(fullfile(self.folder, '*.png')));
        end

        function test_no_title(self)
            self.opts.case_name = '';
            matspace.plotting.setup_plots(self.fig, self.opts);
            self.verifyEqual(self.fig.Name, 'Figure Title');
        end

        function test_not_showing_plot(self)
            self.opts.show_plot = false;
            matspace.plotting.setup_plots(self.fig, self.opts);
            self.verifyEqual(self.fig.Visible, matlab.lang.OnOffSwitchState.off);
        end

        function test_multiple_figs(self)
            self.fig(2) = figure(Name='Second Title', Visible='off');
            plot(axes(self.fig(2)), 0, 0);
            matspace.plotting.setup_plots(self.fig, self.opts);
            self.verifyEqual({self.fig.Name}, {'Testing - Figure Title', 'Testing - Second Title'});
        end

        function test_saving_plot(self)
            self.opts.save_plot = true;
            matspace.plotting.setup_plots(self.fig, self.opts);
            self.verifyTrue(isfile(fullfile(self.folder, 'Testing - Figure Title.png')));
        end

        function test_show_link(self)
            self.opts.save_plot = true;
            self.opts.show_link = true;
            text = evalc('matspace.plotting.setup_plots(self.fig, self.opts);');
            self.verifyTrue(startsWith(text, 'Plots saved to: <a href="'));
        end
    end
end