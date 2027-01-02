classdef test_plot_covariance < matlab.unittest.TestCase %#ok<*PROP>

    % Tests the plot_covariance function with the following cases:
    %     Nominal
    %     Hidden through the options
    %     Overriding the options for saving
    %     Overriding the case name
    %     Overriding the classification
    %     Skipping setup_plots
    %     Original options are not changed
    %     One plot per state
    %     Groups of states with different units
    %     Different states in each filter
    %     States that are not in either filter
    %     Names with a skipped state (x3)
    %     Blank names
    %     Saving with blank names
    %     No active states
    %     No data

    properties
        kf1
        kf2
        opts
        folder
        figs
        names1 = strings(1, 0)
        names2 = strings(1, 0)
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.kf1 = struct(name='KF1', time=0:10, covar=1e-6*ones(3, 11), active=1:3);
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
            fig = matspace.plotting.gnds.plot_covariance(self.kf1, self.kf2, varargin{:}, Opts=self.opts, LogLevel=0);
        end
    end

    methods
        function [fig, err] = plot_states(self, active1, active2, varargin)
            % plots filters with the given states, where the covariance is equal to the state number
            kfs = {[], []};
            active = {active1, active2};
            names = {self.names1, self.names2};
            for i = 1:2
                if ~isempty(active{i})
                    kfs{i} = struct(name=['KF',int2str(i)], time=0:10, covar=active{i}' .* ones(1, 11), ...
                        active=active{i}, chan=names{i});
                end
            end
            [fig, err] = matspace.plotting.gnds.plot_covariance(kfs{:}, varargin{:}, Opts=self.opts, LogLevel=0);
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

        function test_single(self)
            fig = self.plot_states([1 2 3], []);
            self.verifyLength(fig, 3);
            for i = 1:3
                lines = flipud(findall(fig(i), Type='line'));
                self.verifyEqual(lines(1).YData, i * ones(1, 11));
            end
        end

        function test_groups(self)
            fig = self.plot_states([1 2 3], [], Groups={[1 2], 3}, Units=["rad", "m"], SecondUnits=["micro", "milli"]);
            exp = ["Covariance [rad]", "Covariance [\murad]"; "Covariance [m]", "Covariance [mm]"];
            self.assertLength(fig, 2);
            for i = 1:2
                ax = findall(fig(i), Type='axes');
                self.verifyEqual(arrayfun(@(x) string(x.Label.String), reshape(ax(1).YAxis, 1, [])), exp(i, :));
            end
        end

        function test_different_states(self)
            [fig, err] = self.plot_states([1 2 3], [1 2 4], Groups={[1 2], [3 4]});
            self.verifyLength(fig, 2);
            self.verifyEqual(err.covar{'Group 1'}.diff, [0 0]);
            % state 3 is only in the first filter, and state 4 is only in the second
            self.verifyEqual(err.covar{'Group 2'}.one, [3 nan]);
            self.verifyEqual(err.covar{'Group 2'}.two, [nan 4]);
        end

        function test_missing_from_both(self)
            % state 2 is not in either filter, so it does not have a row
            [~, err] = self.plot_states([1 3], [3 4], Groups={1:4});
            self.verifyEqual(err.covar{'Group 1'}.one, [1 3 nan]);
            self.verifyEqual(err.covar{'Group 1'}.two, [nan 3 4]);
        end

        function test_skipped_state(self)
            self.names2 = ["a", "b", "d"];
            fig = self.plot_states([], [1 2 4]);
            self.verifyEqual(string({fig.Name}), "Covariance for State " + ["a", "b", "d"]);
        end

        function test_names_for_every_state(self)
            self.names2 = ["a", "b", "c", "d"];
            fig = self.plot_states([], [1 2 4]);
            self.verifyEqual(string({fig.Name}), "Covariance for State " + ["a", "b", "d"]);
        end

        function test_names_from_both(self)
            self.names1 = ["a", "b", "c"];
            self.names2 = ["not", "used", "d"];
            fig = self.plot_states([1 2 3], [1 2 4]);
            self.verifyEqual(string({fig.Name}), "Covariance for State " + ["a", "b", "c", "d"]);
        end

        function test_blank_names(self)
            % a blank name uses the one from the other filter, and then the state number
            self.names1 = ["a", "", ""];
            self.names2 = ["", "b", ""];
            fig = self.plot_states([1 2 3], [1 2 4], Groups={[1 2], 3, 4});
            self.verifyEqual(string({fig.Name}), "Covariance for State " + ["a,b", "Channel 3", "Channel 4"]);
        end

        function test_saving_blank_names(self)
            % each state needs its own file
            self.names2 = ["", "", ""];
            self.plot_states([], [1 2 4], SavePlot=true, SavePath=self.folder);
            files = dir(fullfile(self.folder, '*.png'));
            self.verifyEqual(sort(string({files.name})), "Covariance for State Channel " + [1 2 4] + ".png");
        end

        function test_no_active(self)
            self.kf1 = rmfield(self.kf1, 'active');
            fig = matspace.plotting.gnds.plot_covariance(self.kf1, [], Opts=self.opts, LogLevel=0);
            self.verifyEqual(string({fig.Name}), "Covariance for State Channel " + (1:3));
        end

        function test_no_data(self)
            fig = matspace.plotting.gnds.plot_covariance([], [], Opts=self.opts, LogLevel=0);
            self.verifyEmpty(fig);
        end
    end
end