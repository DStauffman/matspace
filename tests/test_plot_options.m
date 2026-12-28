classdef test_plot_options < matlab.unittest.TestCase %#ok<*PROP>

    % Tests that all of the plotting functions use the options that can override the ones in Opts:
    %     Saving with SavePlot and SavePath
    %     Saving with only SavePath and the settings in Opts
    %     Not saving with SavePlot
    %     CaseName (as char and string)
    %     Classify
    %     Using the values from Opts when nothing is overridden
    %     Not changing the original Opts
    %     Hiding the figures with show_plot
    %     No data (plot_covariance and setup_plots)

    properties (TestParameter)
        func = {'plot_time_history', 'plot_time_difference', 'plot_bar_breakdown', 'plot_quaternion', ...
            'plot_correlation_matrix', 'plot_histogram', 'plot_monte_carlo', 'plot_population_pyramid', ...
            'plot_attitude', 'plot_covariance', 'plot_states', 'plot_position', 'plot_velocity'};
    end

    properties
        opts
        folder
        figs
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.opts = matspace.plotting.Opts();
            self.opts.show_plot = false;
            folder = self.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            self.folder = folder.Folder;
            % don't save anything outside of the temporary folder, even when the options are ignored
            self.applyFixture(matlab.unittest.fixtures.CurrentFolderFixture(self.folder));
            mkdir(self.folder, 'default');
            mkdir(self.folder, 'chosen');
            self.opts.save_path = fullfile(self.folder, 'default');
            self.figs = findall(groot, 'Type', 'figure');
        end
    end

    methods (TestMethodTeardown)
        function close_figures(self)
            close(setdiff(findall(groot, 'Type', 'figure'), self.figs));
        end
    end

    methods
        function fig = call(self, func, varargin)
            time = 0:10;
            data = [sin(time); cos(time); 0.1*time];
            quat = repmat([0; 0; 0; 1], 1, 11);
            kf   = struct(name='KF1', time=time, att=quat, pos=data, vel=data, state=data, covar=data, active=1:3);
            args = [varargin, {'Opts', self.opts}];
            switch func
                case 'plot_time_history'
                    fig = matspace.plotting.plot_time_history('Test', time, data, args{:});
                case 'plot_time_difference'
                    fig = matspace.plotting.plot_time_difference('Test', time, data, time, 2*data, args{:});
                case 'plot_bar_breakdown'
                    fig = matspace.plotting.plot_bar_breakdown('Test', time, ones(4, 11)/4, args{:});
                case 'plot_quaternion'
                    fig = matspace.plotting.plot_quaternion('Test', time, quat, args{:});
                case 'plot_correlation_matrix'
                    fig = matspace.plotting.plot_correlation_matrix(eye(3), ["a", "b", "c"], args{:});
                case 'plot_histogram'
                    fig = matspace.plotting.plot_histogram('Test', [0.5 1.5 1.5 2.5], 0:3, args{:});
                case 'plot_monte_carlo'
                    fig = matspace.plotting.plot_monte_carlo(time, data, args{:}, Description='Test');
                case 'plot_population_pyramid'
                    fig = matspace.plotting.plot_population_pyramid([0 5 10], [0.2 0.3], [0.3 0.2], args{:});
                otherwise
                    fig = matspace.plotting.gnds.(func)(kf, kf, args{:});
            end
        end

        function num = count(self, name)
            num = length(dir(fullfile(self.folder, name, '*.png')));
        end
    end

    methods (Test)
        function test_saving(self, func)
            fig = self.call(func, 'SavePlot', true, 'SavePath', fullfile(self.folder, 'chosen'));
            self.verifyNotEmpty(fig);
            self.verifyEqual(self.count('chosen'), length(fig));
            self.verifyEqual(self.count('default'), 0);
        end

        function test_save_path(self, func)
            self.opts.save_plot = true;
            fig = self.call(func, 'SavePath', fullfile(self.folder, 'chosen'));
            self.verifyEqual(self.count('chosen'), length(fig));
            self.verifyEqual(self.count('default'), 0);
        end

        function test_not_saving(self, func)
            self.opts.save_plot = true;
            self.call(func, 'SavePlot', false);
            self.verifyEqual(self.count('default'), 0);
        end

        function test_labels(self, func)
            self.opts.case_name = 'Original';
            fig = self.call(func, 'CaseName', 'Testing', 'Classify', 'UNCLASSIFIED');
            for i = 1:length(fig)
                self.verifyTrue(startsWith(fig(i).Name, 'Testing - '));
                self.verifyNotEmpty(findall(fig(i), 'String', 'UNCLASSIFIED'));
            end
            self.verifyEqual(self.opts.case_name, 'Original');
        end

        function test_string_name(self, func)
            fig = self.call(func, 'CaseName', "Testing");
            self.verifyTrue(startsWith(fig(1).Name, 'Testing - '));
        end

        function test_from_opts(self, func)
            self.opts.case_name = 'Original';
            self.opts.save_plot = true;
            self.opts.classify  = 'UNCLASSIFIED';
            fig = self.call(func);
            self.verifyTrue(startsWith(fig(1).Name, 'Original - '));
            self.verifyNotEmpty(findall(fig(1), 'String', 'UNCLASSIFIED'));
            self.verifyEqual(self.count('default'), length(fig));
        end

        function test_hidden(self, func)
            fig = self.call(func);
            for i = 1:length(fig)
                self.verifyEqual(fig(i).Visible, matlab.lang.OnOffSwitchState.off);
            end
        end

        function test_no_data(self)
            kf = struct(name='KF1', time=0:10, covar=ones(3, 11)); %#ok<NASGU>
            [text, fig] = evalc('matspace.plotting.gnds.plot_covariance(kf, kf, Opts=self.opts);');
            self.verifyEmpty(fig);
            self.verifySubstring(text, 'No Covariance data was provided, so no plots were generated.');
        end

        function test_setup_plots_inputs(self)
            matspace.plotting.setup_plots(gobjects(1, 0), self.opts);
            matspace.plotting.setup_plots([], self.opts);
            self.verifyError(@() matspace.plotting.setup_plots('bad', self.opts), 'matspace:setup_plots:BadFigures');
        end
    end
end