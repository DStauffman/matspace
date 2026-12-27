classdef test_plot_position < matlab.unittest.TestCase

    % Tests the plot_position function with the following cases:
    %     Single Kf structure (x2)
    %     Comparison
    %     Error output
    %     Names from the structures, arguments and options
    %     Datetimes
    %     Overridden options
    %     Missing field
    %     No data
    %     Truth (not implemented)

    properties
        fig_hand,
        gnd1,
        gnd2,
        opts,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand  = gobjects(1, 0);
            self.gnd1      = struct(name='KF1', time=0:10);
            self.gnd1.pos  = 1e6 * [1; 2; 3] + 1e3 * (0:10);
            self.gnd2      = struct(name='KF2', time=2:12);
            self.gnd2.pos  = 1e6 * [1; 2; 3] + 1e3 * (2:12) + [10; 20; -30];
            self.opts      = matspace.plotting.Opts();
            self.opts.show_plot = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function text = get_legends(self)
            % Gets all the legend entries from the figures
            legends = findobj(self.fig_hand, 'Type', 'Legend');
            text = string([legends.String]);
        end
    end

    methods (Test)
        function test_single(self)
            self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, [], Opts=self.opts);
            self.verifyNotEmpty(self.fig_hand);
        end

        function test_second_only(self)
            self.fig_hand = matspace.plotting.gnds.plot_position([], self.gnd2, Opts=self.opts);
            self.verifyNotEmpty(self.fig_hand);
        end

        function test_comp(self)
            self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Opts=self.opts);
            self.verifyNotEmpty(self.fig_hand);
            self.verifyEqual(char(self.fig_hand(1).Visible), 'off');
        end

        function test_errs(self)
            [self.fig_hand, err] = matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Opts=self.opts);
            self.verifyEqual(fieldnames(err), {'pos'});
            self.verifyEqual(err.pos.diff(:), [10; 20; 30], AbsTol=1e-6);
        end

        function test_names(self)
            % from the structures
            self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Opts=self.opts);
            text = self.get_legends();
            self.verifyTrue(any(contains(text, 'KF1')) && any(contains(text, 'KF2')));
            close(self.fig_hand);
            % from the arguments
            self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Opts=self.opts, ...
                NameOne='First', NameTwo='Second');
            text = self.get_legends();
            self.verifyTrue(any(contains(text, 'First')) && any(contains(text, 'Second')));
            self.verifyFalse(any(contains(text, 'KF')));
            close(self.fig_hand);
            % from the options
            self.opts.names = ["Alpha", "Beta"];
            self.fig_hand = matspace.plotting.gnds.plot_position(rmfield(self.gnd1, 'name'), ...
                rmfield(self.gnd2, 'name'), Opts=self.opts);
            text = self.get_legends();
            self.verifyTrue(any(contains(text, 'Alpha')) && any(contains(text, 'Beta')));
        end

        function test_datetimes(self)
            date_zero = datetime(2020, 12, 19, 14, 20, 0);
            self.gnd1.time = date_zero + seconds(self.gnd1.time);
            self.gnd2.time = date_zero + seconds(self.gnd2.time);
            self.opts.date_zero = date_zero;
            [self.fig_hand, err] = matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Opts=self.opts);
            self.verifyNotEmpty(self.fig_hand);
            self.verifyEqual(err.pos.diff(:), [10; 20; 30], AbsTol=1e-6);
        end

        function test_overrides(self)
            [self.fig_hand, err] = matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Opts=self.opts, ...
                UseMean=true, MakeSubplots=false, SecondUnits={'Mm', 1e-6}, LegendScale='mega', ...
                SkipSetupPlots=true, LogLevel=0);
            self.verifyNotEmpty(self.fig_hand);
            self.verifyEqual(err.pos.diff(:), [10; 20; -30], AbsTol=1e-6);
        end

        function test_missing_field(self)
            self.gnd2 = rmfield(self.gnd2, 'pos');
            self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Opts=self.opts);
            self.verifyNotEmpty(self.fig_hand);
        end

        function test_no_data(self)
            self.fig_hand = matspace.plotting.gnds.plot_position([], [], Opts=self.opts);
            self.verifyEmpty(self.fig_hand);
        end

        function test_truth(self)
            self.verifyError(@() matspace.plotting.gnds.plot_position(self.gnd1, self.gnd2, Truth=self.gnd1), ...
                'matspace:plotting:NotImplemented');
        end
    end
end
