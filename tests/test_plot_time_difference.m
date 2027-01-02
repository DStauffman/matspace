classdef test_plot_time_difference < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the plot_time_difference function with the following cases:
    %     Nominal
    %     Error output
    %     Only one set of data
    %     Separate plots
    %     RMS limits
    %     No data
    %     Ignoring zeros
    %     Overriding the options

    properties
        fig_hand,
        time_one,
        time_two,
        data_one,
        data_two,
        opts,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand = gobjects(1, 0);
            self.time_one = 0:10;
            self.time_two = 2:12;
            self.data_one = [sin(self.time_one); cos(self.time_one)];
            self.data_two = [sin(self.time_two); cos(self.time_two)] + [0.5; -0.25];
            self.opts     = matspace.plotting.Opts();
            self.opts.show_plot = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function err = make_plot(self, varargin)
            % plots both sets of data and returns the errors
            [self.fig_hand, err] = matspace.plotting.plot_time_difference('Test', self.time_one, self.data_one, ...
                self.time_two, self.data_two, varargin{:}, Opts=self.opts, LogLevel=0);
        end
    end

    methods (Test)
        function test_nominal(self)
            self.make_plot(Units='m');
            self.verifyLength(self.fig_hand, 1);
            ax = findall(self.fig_hand, Type='axes');
            self.assertLength(ax, 2);
            for i = 1:2
                self.verifyEqual(string(ax(i).YAxis(1).Label.String), "Test [m]");
            end
        end

        function test_errors(self)
            err = self.make_plot();
            self.verifyEqual(err.diff, [0.5 0.25], AbsTol=1e-12);
        end

        function test_one_set(self)
            self.fig_hand = matspace.plotting.plot_time_difference('Test', self.time_one, self.data_one, [], [], ...
                Opts=self.opts, LogLevel=0);
            self.verifyLength(self.fig_hand, 1);
            self.verifyLength(findall(self.fig_hand, Type='axes'), 1);
        end

        function test_separate_plots(self)
            self.opts.sub_plots = false;
            self.make_plot();
            self.verifyLength(self.fig_hand, 2);
        end

        function test_rms_limits(self)
            % use an error that grows with time, and then limit the RMS to a single point
            self.data_two = [sin(self.time_two); cos(self.time_two)] + self.time_two;
            self.opts.rms_xmin = 5;
            self.opts.rms_xmax = 5;
            err = self.make_plot();
            self.verifyEqual(err.diff, [5 5], AbsTol=1e-12);
        end

        function test_no_data(self)
            [text, fig, err] = evalc(['matspace.plotting.plot_time_difference(''Test'', self.time_one, [], ', ...
                'self.time_two, [], IgnoreEmpties=true, LogLevel=5)']);
            self.verifyEqual(strtrim(text), 'Test plot skipped due to missing data.');
            self.verifyEmpty(fig);
            self.verifyEmpty(err);
            % is the same without ignoring the empty channels
            fig = matspace.plotting.plot_time_difference('Test', self.time_one, [], self.time_two, [], LogLevel=0);
            self.verifyEmpty(fig);
        end

        function test_ignore_zeros(self)
            zero = zeros(2, 11);
            fig = matspace.plotting.plot_time_difference('Test', self.time_one, zero, self.time_two, zero, ...
                IgnoreEmpties=true, LogLevel=0);
            self.verifyEmpty(fig);
        end

        function test_overrides(self)
            folder = self.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            self.make_plot(SavePlot=true, SavePath=folder);
            files = dir(fullfile(folder, '*.png'));
            self.verifyEqual({files.name}, {'Test.png'});
            self.verifyFalse(self.opts.save_plot);
        end
    end
end