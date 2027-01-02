classdef test_plot_attitude < matlab.unittest.TestCase %#ok<*PROP>

    % Tests the plot_attitude function with the following cases:
    %     Nominal
    %     Hidden through the options
    %     Overriding the options for saving
    %     Overriding the case name
    %     Overriding the classification
    %     Skipping setup_plots
    %     Original options are not changed
    %     Calculated differences
    %     Only one input
    %     A field that is only in one input, or in neither
    %     No data
    %     Truth
    %     More than one field

    properties
        kf1
        kf2
        opts
        folder
        figs
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.kf1 = struct(name='KF1', time=0:10, att=repmat([0; 0; 0; 1], 1, 11));
            self.kf2 = self.kf1;
            self.kf2.name = 'KF2';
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
            fig = matspace.plotting.gnds.plot_attitude(self.kf1, self.kf2, varargin{:}, Opts=self.opts, LogLevel=0);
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

        function test_differences(self)
            self.kf2.att = repmat(matspace.quaternions.qrot(1, 50e-6), 1, 11);
            [~, err] = matspace.plotting.gnds.plot_attitude(self.kf1, self.kf2, Opts=self.opts, LogLevel=0);
            self.verifyEqual(err.att.mag, 50e-6, RelTol=1e-6);
        end

        function test_only_one(self)
            self.verifyNotEmpty(matspace.plotting.gnds.plot_attitude(self.kf1, [], Opts=self.opts, LogLevel=0));
            self.verifyNotEmpty(matspace.plotting.gnds.plot_attitude([], self.kf2, Opts=self.opts, LogLevel=0));
        end

        function test_missing_in_one(self)
            kf = rmfield(self.kf1, 'att');
            self.verifyNotEmpty(matspace.plotting.gnds.plot_attitude(self.kf1, kf, Opts=self.opts, LogLevel=0));
            self.verifyNotEmpty(matspace.plotting.gnds.plot_attitude(kf, self.kf2, Opts=self.opts, LogLevel=0));
        end

        function test_missing_in_both(self)
            kf = rmfield(self.kf1, 'att');
            self.verifyError(@() matspace.plotting.gnds.plot_attitude(kf, kf, Opts=self.opts, LogLevel=0), ...
                'matspace:plotting:MissingField');
            self.verifyError(@() matspace.plotting.gnds.plot_attitude(kf, [], Opts=self.opts, LogLevel=0), ...
                'matspace:plotting:MissingField');
        end

        function test_no_data(self)
            self.verifyEmpty(matspace.plotting.gnds.plot_attitude([], [], Opts=self.opts, LogLevel=0));
        end

        function test_truth(self)
            self.verifyError(@() self.call(Truth=self.kf1), 'matspace:plotting:NotImplemented');
        end

        function test_fields(self)
            self.kf1.att2 = self.kf1.att;
            fields = dictionary(["att", "att2"], ["Body Attitude", "Sensor Attitude"]);
            [fig, err] = matspace.plotting.gnds.plot_attitude(self.kf1, [], Opts=self.opts, Fields=fields, LogLevel=0);
            self.verifyEqual(string({fig.Name}), ["Body Attitude", "Sensor Attitude"]);
            self.verifyEqual(fieldnames(err), {'att'; 'att2'});
        end
    end
end