classdef test_plot_velocity < matlab.unittest.TestCase

    % Tests the plot_velocity function with the following cases:
    %     Single Kf structure
    %     Comparison with error output
    %     Units on the axis
    %     Custom fields
    %     Labels and data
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
            self.gnd1.vel  = 1e3 * [1; 2; 3] + (0:10);
            self.gnd2      = struct(name='KF2', time=2:12);
            self.gnd2.vel  = 1e3 * [1; 2; 3] + (2:12) + [1; 2; -3];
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
            self.fig_hand = matspace.plotting.gnds.plot_velocity(self.gnd1, [], Opts=self.opts);
            self.verifyNotEmpty(self.fig_hand);
        end

        function test_comp(self)
            [self.fig_hand, err] = matspace.plotting.gnds.plot_velocity(self.gnd1, self.gnd2, Opts=self.opts);
            self.verifyNotEmpty(self.fig_hand);
            self.verifyEqual(fieldnames(err), {'vel'});
            self.verifyEqual(err.vel.diff(:), [1; 2; 3], AbsTol=1e-9);
        end

        function test_units(self)
            self.fig_hand = matspace.plotting.gnds.plot_velocity(self.gnd1, self.gnd2, Opts=self.opts);
            axes_hand = findobj(self.fig_hand, 'Type', 'Axes');
            labels = arrayfun(@(x) string(x.YAxis(1).Label.String), axes_hand);
            self.verifyTrue(any(contains(labels, '[m/s]')));
        end

        function test_fields(self)
            self.gnd1.vel_ned = self.gnd1.vel;
            fields = dictionary('vel_ned', 'NED Velocity');
            [self.fig_hand, err] = matspace.plotting.gnds.plot_velocity(self.gnd1, [], Opts=self.opts, ...
                Fields=fields, Units='m/s');
            self.verifyNotEmpty(self.fig_hand);
            self.verifyEqual(fieldnames(err), {'vel_ned'});
        end

        function test_labels_and_data(self)
            self.fig_hand = matspace.plotting.gnds.plot_velocity(self.gnd1, [], Opts=self.opts);
            self.verifyEqual(self.get_ylabels(), {["Velocity [m/s]", "Velocity [km/s]"]});
            self.verifyEqual(self.get_first_line(1), self.gnd1.vel(1, :));
        end

        function test_truth(self)
            self.verifyError(@() matspace.plotting.gnds.plot_velocity(self.gnd1, [], Truth=self.gnd2, Opts=self.opts), ...
                'matspace:plotting:NotImplemented');
        end
    end
end