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
    %     Labels and data
    %     Default units for each field
    %     Given units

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

    methods
        function labels = get_ylabels(self)
            % gets the Y labels from every axes, with one cell per figure
            labels = cell(1, length(self.fig_hand));
            for i = 1:length(labels)
                ax = flipud(findall(self.fig_hand(i), Type='axes'));
                labels{i} = strings(1, 0);
                for j = 1:length(ax)
                    for k = 1:length(ax(j).YAxis)
                        labels{i}(end + 1) = string(ax(j).YAxis(k).Label.String);
                    end
                end
                labels{i} = labels{i}(labels{i} ~= "");
            end
        end

        function data = get_first_line(self, ix)
            % gets the Y data for the first line in the given figure
            lines = flipud(findall(self.fig_hand(ix), Type='line'));
            data = lines(1).YData;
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

        function test_labels_and_data(self)
            self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, [], Opts=self.opts);
            self.verifyEqual(self.get_ylabels(), {["Position [m]", "Position [km]"]});
            self.verifyEqual(self.get_first_line(1), self.gnd1.pos(1, :));
        end

        function test_units_by_field(self)
            self.gnd1.vel = ones(3, 11);
            exp = dictionary("pos", {["Position [m]", "Position [km]"]}, "vel", {["Velocity [m/s]", "Velocity [km/s]"]});
            for fields = {["pos", "vel"], ["vel", "pos"]}
                names = replace(fields{1}, ["pos", "vel"], ["Position", "Velocity"]);
                self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, [], Opts=self.opts, ...
                    Fields=dictionary(fields{1}, names));
                self.verifyEqual(self.get_ylabels(), {exp{fields{1}(1)}, exp{fields{1}(2)}});
                close(self.fig_hand);
                self.fig_hand = gobjects(1, 0);
            end
        end

        function test_given_units(self)
            self.fig_hand = matspace.plotting.gnds.plot_position(self.gnd1, [], Opts=self.opts, Units='ft', SecondUnits=nan);
            self.verifyEqual(self.get_ylabels(), {"Position [ft]"});
        end
    end
end