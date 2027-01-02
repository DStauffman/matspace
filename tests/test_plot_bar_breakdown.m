classdef test_plot_bar_breakdown < matlab.unittest.TestCase

    % Tests the plot_bar_breakdown function with the following cases:
    %     Nominal
    %     Defaults
    %     With label
    %     With opts
    %     With legend
    %     Null data
    %     Bad legend
    %     With Colormap
    %     Sliding mean and subsampling, for both rows and columns
    %     Dates with options in seconds

    properties
        fig_hand,
        time,
        data,
        description,
        elements,
        opts,
        fig_visible,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand = gobjects(1, 0);
            self.time = 0:1/12:5;
            num_bins = 5;
            self.data = rand(num_bins, length(self.time));
            mag = sum(self.data, 1);
            self.data = self.data ./ mag;
            self.description = "Plot bar testing";
            self.elements = ["Value 1", "Value 2", "Value 3", "Value 4", "Value 5"];
            self.opts = matspace.plotting.Opts();
            self.opts.show_plot = false;
            self.fig_visible = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function check_same(self, exp_data, exp_time, varargin)
            % checks that the options give the same bars as the expected data, for both rows and columns
            func = @matspace.plotting.plot_bar_breakdown;
            fig_exp = func(self.description, exp_time, exp_data, FigVisible=self.fig_visible);
            fig_rows = func(self.description, self.time, self.data, varargin{:}, FigVisible=self.fig_visible);
            fig_cols = func(self.description, self.time, self.data.', varargin{:}, DataAsRows=false, ...
                FigVisible=self.fig_visible);
            self.fig_hand = [fig_exp, fig_rows, fig_cols];
            exp_bars = findall(fig_exp, Type='patch');
            self.assertNotEmpty(exp_bars);
            for fig = [fig_rows, fig_cols]
                bars = findall(fig, Type='patch');
                self.assertLength(bars, length(exp_bars));
                for i = 1:length(bars)
                    self.verifyEqual(bars(i).XData, exp_bars(i).XData);
                    self.verifyEqual(bars(i).YData, exp_bars(i).YData, AbsTol=1e-10);
                end
            end
        end
    end

    methods (Test)
        function test_normal(self)
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, self.data, ...
                opts=self.opts, elements=self.elements, FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_defaults(self)
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, self.data, ...
                FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_opts(self)
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, self.data, ...
                opts=self.opts, FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_elements(self)
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, self.data, ...
                elements=self.elements, FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_ignore_zeros(self)
            self.data(:, 2) = 0;
            self.data(:, 4) = nan;
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, self.data, ...
                IgnoreEmpties=true, FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_null_data(self)
            self.fig_hand = matspace.plotting.plot_bar_breakdown("", self.time, [], FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 0);
        end

        function test_colormap(self)
            self.opts.colormap = matspace.plotting.colors.dark2();
            color_map = matspace.plotting.colors.paired();
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, self.data, ...
                Opts=self.opts, ColorMap=color_map, FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_bad_elements(self)
            self.verifyError(@() matspace.plotting.plot_bar_breakdown(self.description, self.time, ...
                self.data, elements=self.elements(:, 1:end-1), FigVisible=self.fig_visible), 'matspace:plotting:SizeMismatch');
        end

        function test_single_point(self)
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time(1), self.data(:, 1), ...
                FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_new_colormap(self)
            self.opts.colormap = sky(256);
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, self.data, ...
                opts=self.opts, FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_datetime(self)
            dates = datetime(2020, 01, 11, 12, 00, 00) + seconds(0:120:7200);
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, dates, self.data, ...
                opts=self.opts, TimeUnits="datetime", FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_data_as_rows(self)
            self.fig_hand = matspace.plotting.plot_bar_breakdown(self.description, self.time, ...
                self.data', opts=self.opts, elements=self.elements, DataAsRows=false, FigVisible=self.fig_visible);
            self.verifyEqual(length(self.fig_hand), 1);
        end

        function test_slide_by(self)
            % average of each point and the next two, except at the end, and without changing any NaNs
            self.time = 1:5;
            self.data = [0.1 0.2 0.6 0.4 0.8; 0.4 nan 0.2 0.1 0.3];
            self.check_same([0.3 0.4 0.6 0.6 0.8; 0.3 nan 0.2 0.2 0.3], self.time, SlideBy=3);
        end

        function test_slide_by_one(self)
            self.check_same(self.data, self.time, SlideBy=1);
        end

        function test_slide_by_everything(self)
            % more points than there are in the data
            self.time = 1:3;
            self.data = [0.1 0.2 0.6];
            self.check_same([0.3 0.4 0.6], self.time, SlideBy=10);
        end

        function test_sub_by(self)
            self.check_same(self.data(:, 1:4:end), self.time(1:4:end), SubBy=4);
        end

        function test_slide_and_sub(self)
            self.time = 1:5;
            self.data = [0.1 0.3 0.6 0.4 0.8];
            self.check_same([0.2 0.5 0.8], [1 3 5], SlideBy=2, SubBy=2);
        end

        function test_date_options(self)
            % options in seconds are converted to dates when the data uses them
            dates = datetime(2026, 1, 1) + seconds(0:length(self.time)-1);
            self.opts.date_zero = datetime(2026, 1, 1);
            self.opts.rms_xmin = 2;
            self.fig_hand = matspace.plotting.plot_bar_breakdown('Dates', dates, self.data, Opts=self.opts, ...
                FigVisible=self.fig_visible);
            self.verifyLength(self.fig_hand, 1);
        end
    end
end