classdef test_plot_population_pyramid < matlab.unittest.TestCase

    % Tests the plot_population_pyramid function with the following cases:
    %     Nominal
    %     Default colors
    %     Colors (by name, hex code and RGB)
    %     Bad colors (error)
    %     Names and title

    properties
        age_bins
        male_per
        fmal_per
        opts
        fig
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.age_bins = [0, 5, 10, 15, 20, 1000];
            self.male_per = [500, 400, 300, 200, 100] / 3000;
            self.fmal_per = [450, 375, 325, 225, 125] / 3000;
            self.opts     = matspace.plotting.Opts();
            self.opts.show_plot = false;
        end
    end

    methods (TestMethodTeardown)
        function close_figure(self)
            close(self.fig);
        end
    end

    methods
        function bars = call(self, varargin)
            this_fig = matspace.plotting.plot_population_pyramid(self.age_bins, self.male_per, self.fmal_per, ...
                varargin{:}, Opts=self.opts);
            self.fig = [self.fig, this_fig];
            bars = [findobj(this_fig, 'DisplayName', 'Male'), findobj(this_fig, 'DisplayName', 'Female')];
        end
    end

    methods (Test)
        function test_nominal(self)
            bars = self.call();
            self.verifyEqual(bars(1).YData, -100 * self.male_per, AbsTol=1e-12);
            self.verifyEqual(bars(2).YData, 100 * self.fmal_per, AbsTol=1e-12);
        end

        function test_default_colors(self)
            bars = self.call();
            self.verifyEqual(bars(1).FaceColor, [0 0 1]);
            self.verifyEqual(bars(2).FaceColor, [1 0 0]);
        end

        function test_colors(self)
            bars = self.call('Color1', 'g', 'Color2', "magenta");
            self.verifyEqual(bars(1).FaceColor, [0 1 0]);
            self.verifyEqual(bars(2).FaceColor, [1 0 1]);
            bars = self.call('Color1', '#ff0000', 'Color2', [0.1 0.2 0.3]);
            self.verifyEqual(bars(1).FaceColor, [1 0 0]);
            self.verifyEqual(bars(2).FaceColor, [0.1 0.2 0.3]);
        end

        function test_bad_colors(self)
            for color = {'not_a_color', [1 2 3], [0.5 0.5], []}
                self.verifyError(@() self.call('Color1', color{1}), 'MATLAB:InputParser:ArgumentFailedValidation');
                self.verifyError(@() self.call('Color2', color{1}), 'MATLAB:InputParser:ArgumentFailedValidation');
            end
        end

        function test_names(self)
            self.call('Title', 'New Title', 'Name1', 'Left', 'Name2', 'Right');
            self.verifyEqual(self.fig.Name, 'New Title');
            self.verifyLength(findobj(self.fig, 'DisplayName', 'Left'), 1);
            self.verifyLength(findobj(self.fig, 'DisplayName', 'Right'), 1);
        end
    end
end