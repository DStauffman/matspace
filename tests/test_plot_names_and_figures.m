classdef test_plot_names_and_figures < matlab.unittest.TestCase

    % Tests that the comparison plots label both data sets and can be split into separate figures, for:
    %     plot_attitude
    %     plot_covariance
    %     plot_states
    %     plot_position
    %     plot_velocity
    %     plot_quaternion
    %     plot_time_difference

    properties (TestParameter)
        gnd_func = {'plot_attitude', 'plot_covariance', 'plot_states', 'plot_position', 'plot_velocity'};
    end

    properties
        fig_hand,
        kf1,
        kf2,
        opts,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand = gobjects(1, 0);
            time = 0:10;
            self.kf1 = struct(name='KF1', time=time, active=1:3);
            self.kf1.att = matspace.quaternions.qrot(1, 0.01 * time);
            self.kf2 = struct(name='KF2', time=time, active=1:3);
            self.kf2.att = matspace.quaternions.qrot(1, 0.01 * time + 0.001);
            for field = ["covar", "state", "pos", "vel"]
                self.kf1.(field) = [1; 2; 3] + time;
                self.kf2.(field) = [1; 2; 3] + time + 0.1;
            end
            self.opts = matspace.plotting.Opts();
            self.opts.show_plot = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function verify_names(self, name_one, name_two)
            % Checks that both names are in the legends
            legends = findobj(self.fig_hand, 'Type', 'Legend');
            text = string([legends.String]);
            self.verifyTrue(any(contains(text, name_one)), "Missing name: " + name_one);
            self.verifyTrue(any(contains(text, name_two)), "Missing name: " + name_two);
        end
    end

    methods (Test)
        function test_gnd_structure_names(self, gnd_func)
            func = str2func("matspace.plotting.gnds." + gnd_func);
            self.fig_hand = func(self.kf1, self.kf2, Opts=self.opts, FigVisible=false);
            self.verify_names('KF1', 'KF2');
        end

        function test_gnd_argument_names(self, gnd_func)
            func = str2func("matspace.plotting.gnds." + gnd_func);
            self.fig_hand = func(self.kf1, self.kf2, Opts=self.opts, FigVisible=false, ...
                NameOne='First', NameTwo='Second');
            self.verify_names('First', 'Second');
        end

        function test_gnd_separate_figures(self, gnd_func)
            func = str2func("matspace.plotting.gnds." + gnd_func);
            self.fig_hand = func(self.kf1, self.kf2, Opts=self.opts, FigVisible=false, MakeSubplots=false);
            self.verifyGreaterThan(length(self.fig_hand), 1);
        end

        function test_quaternion_names(self)
            self.fig_hand = matspace.plotting.plot_quaternion('Quat', self.kf1.time, self.kf1.att, ...
                self.kf2.time, self.kf2.att, Opts=self.opts, FigVisible=false, NameOne='First', NameTwo='Second');
            self.verify_names('First', 'Second');
        end

        function test_time_difference_names(self)
            self.fig_hand = matspace.plotting.plot_time_difference('Diff', self.kf1.time, self.kf1.pos, ...
                self.kf2.time, self.kf2.pos, Opts=self.opts, FigVisible=false, NameOne='First', NameTwo='Second');
            self.verify_names('First', 'Second');
        end
    end
end
