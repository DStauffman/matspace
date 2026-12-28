classdef test_plot_quaternion < matlab.unittest.TestCase %#ok<*PROP>

    % Tests the plot_quaternion function with the following cases:
    %     Nominal
    %     Hidden through the options
    %     Overriding the options for saving
    %     Overriding the case name
    %     Overriding the classification
    %     Skipping setup_plots
    %     Original options are not changed

    properties
        time
        quat
        opts
        folder
        figs
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.time = 0:10;
            self.quat = matspace.quaternions.quat_norm([0.1; -0.2; 0.3; 0.9] + 0.01 * sin(self.time + (1:4)'));
            self.opts = matspace.plotting.Opts();
            self.opts.show_plot = false;
            folder = self.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            self.folder = folder.Folder;
            self.figs = findall(groot, 'Type', 'figure');
        end
    end

    methods (TestMethodTeardown)
        function close_figures(self)
            close(setdiff(findall(groot, 'Type', 'figure'), self.figs));
        end
    end

    methods
        function fig = call(self, varargin)
            fig = matspace.plotting.plot_quaternion('Quat', self.time, self.quat, varargin{:}, Opts=self.opts, LogLevel=0);
        end
    end

    methods (Test)
        function test_nominal(self)
            fig = self.call();
            self.verifyNotEmpty(fig);
            self.verifyEmpty(dir(fullfile(self.folder, '*.png')));
        end

        function test_hidden(self)
            fig = self.call();
            self.verifyEqual(fig(1).Visible, matlab.lang.OnOffSwitchState.off);
        end

        function test_saving(self)
            fig = self.call(SavePlot=true, SavePath=self.folder);
            self.verifyLength(dir(fullfile(self.folder, '*.png')), length(fig));
        end

        function test_not_saving(self)
            self.opts.save_plot = true;
            self.opts.save_path = self.folder;
            self.call(SavePlot=false);
            self.verifyEmpty(dir(fullfile(self.folder, '*.png')));
        end

        function test_case_name(self)
            fig = self.call(CaseName='Testing');
            self.verifyTrue(startsWith(fig(1).Name, 'Testing - '));
        end

        function test_classify(self)
            fig = self.call(Classify='UNCLASSIFIED');
            self.verifyNotEmpty(findall(fig(1), 'String', 'UNCLASSIFIED'));
        end

        function test_skip_setup_plots(self)
            self.opts.case_name = 'Testing';
            fig = self.call(SkipSetupPlots=true);
            self.verifyFalse(startsWith(fig(1).Name, 'Testing'));
        end

        function test_original_opts(self)
            self.call(SavePlot=true, SavePath=self.folder, CaseName='Testing');
            self.verifyFalse(self.opts.save_plot);
            self.verifyEqual(self.opts.case_name, matspace.plotting.Opts().case_name);
        end
    end
end