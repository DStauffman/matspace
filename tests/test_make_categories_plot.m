classdef test_make_categories_plot < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the make_categories_plot function with the following cases:
    %     Nominal
    %     Minimal inputs
    %     Datashader
    %     Default category names
    %     Numeric categories
    %     Unused category names
    %     No data
    %     Single lines (as subplots and as separate figures)
    %     Single lines that include zero

    properties
        fig_hand,
        description,
        time,
        data,
        cats,
        cat_names,
        name,
        elements,
        units,
        time_units,
        start_date,
        rms_xmin,
        rms_xmax,
        disp_xmin,
        disp_xmax,
        make_subplots,
        single_lines,
        color_map,
        use_mean,
        plot_zero,
        show_rms,
        legend_loc,
        second_units,
        legend_scale,  % need this?
        ylabel,
        data_as_rows,
        use_zoh,
        label_vert_lines,
        fig_visible,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand         = gobjects(1, 0);
            self.description      = 'Values vs Time';
            self.time             = -10:0.1:10;
            self.data             = self.time + cos(self.time);
            self.cats             = repmat(matspace.enum.MeasStatus.accepted, size(self.time));
            self.cats(50:100)     = matspace.enum.MeasStatus.rejected;
            self.cat_names        = dictionary(0, "rejected", 1, "accepted");
            self.name             = '';
            self.elements         = strings(1, 0);
            self.units            = '';
            self.time_units       = 'sec';
            self.start_date       = '';
            self.rms_xmin         = -inf;
            self.rms_xmax         = inf;
            self.disp_xmin        = -inf;
            self.disp_xmax        = inf;
            self.make_subplots    = true;
            self.single_lines     = false;
            self.color_map        = matspace.plotting.colors.paired();
            self.use_mean         = false;
            self.plot_zero        = false;
            self.show_rms         = true;
            self.legend_loc       = 'best';
            self.second_units     = 'unity';
            self.ylabel           = '';
            self.data_as_rows     = true;
            self.use_zoh          = false;
            self.label_vert_lines = true;
            self.fig_visible      = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods (Static)
        function labels = get_labels(fig)
            % gets the labels of all the lines, in the order they were plotted
            lines = flipud(findobj(fig, Type='line'));
            labels = reshape(string({lines.DisplayName}), 1, []);
        end
    end

    methods (Test)
        function test_nominal(self)
            self.fig_hand = matspace.plotting.make_categories_plot(...
                self.description, ...
                self.time, ...
                self.data, ...
                self.cats, ...
                CatNames=self.cat_names, ...
                Name=self.name, ...
                Elements=self.elements, ...
                Units=self.units, ...
                TimeUnits=self.time_units, ...
                StartDate=self.start_date, ...
                RmsXmin=self.rms_xmin, ...
                RmsXmax=self.rms_xmax, ...
                DispXmin=self.disp_xmin, ...
                DispXmax=self.disp_xmax, ...
                MakeSubplots=self.make_subplots, ...
                SingleLines=self.single_lines, ...
                ColorMap=self.color_map, ...
                UseMean=self.use_mean, ...
                PlotZero=self.plot_zero, ...
                ShowRms=self.show_rms, ...
                LegendLoc=self.legend_loc, ...
                SecondUnits=self.second_units, ...
                YLabel=self.ylabel, ...
                DataAsRows=self.data_as_rows, ...
                UseZoh=self.use_zoh, ...
                LabelVertLines=self.label_vert_lines, ...
                FigVisible=self.fig_visible);
        end

        function test_minimal(self)
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, self.data, self.cats);
        end

        function test_datashader_cats(self)
            time = 1:10000;
            data = time + sin(time / pi / 100);
            cats = repmat(matspace.enum.MeasStatus.accepted, size(time));
            cats(500:1000) = matspace.enum.MeasStatus.rejected;
            % TODO: update once datashader is implemented, for now it must not silently skip the data
            self.verifyError(@() matspace.plotting.make_categories_plot(self.description, time, data, cats, ...
                UseDatashader=true, FigVisible=false), 'matspace:plotting:NotImplemented');
            self.fig_hand = findall(groot, Type='figure', Name=self.description + " Channel 1");
        end

        function test_default_names(self)
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, self.data, self.cats, ...
                ShowRms=false, FigVisible=false);
            self.verifyEqual(self.get_labels(self.fig_hand), ["Channel 1 Status=accepted", "Channel 1 Status=rejected"]);
        end

        function test_numeric_cats(self)
            cats = ones(size(self.time));
            cats(50:100) = 0;
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, self.data, cats, ...
                CatNames=self.cat_names, ShowRms=false, FigVisible=false);
            self.verifyEqual(self.get_labels(self.fig_hand), ["Channel 1 rejected", "Channel 1 accepted"]);
        end

        function test_unused_names(self)
            cats = 2 * ones(size(self.time));
            cats(50:100) = 0;
            cat_names = dictionary([0 1 2], ["A", "B", "C"]);
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, self.data, cats, ...
                CatNames=cat_names, ColorMap=self.color_map, ShowRms=false, FigVisible=false);
            self.verifyEqual(self.get_labels(self.fig_hand), ["Channel 1 A", "Channel 1 C"]);
            % the unused name still uses up a color
            line = findobj(self.fig_hand, Type='line', DisplayName='Channel 1 C');
            self.verifyEqual(line.Color, self.color_map(3, :), AbsTol=1e-12);
        end

        function test_no_data(self)
            text = evalc("fig = matspace.plotting.make_categories_plot('No Data', [], [], [], FigVisible=false);");
            self.verifyEmpty(fig);
            self.verifySubstring(text, 'no plot was generated for "No Data"');
            text = evalc("fig = matspace.plotting.make_categories_plot('No Data', [], [], [], LogLevel=0);");
            self.verifyEmpty(fig);
            self.verifyEmpty(text);
        end

        function test_single_lines_subplots(self)
            data = [self.data; self.data / 2; -self.data];
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, data, self.cats, ...
                CatNames=self.cat_names, SingleLines=true, MakeSubplots=true, ShowRms=false, Units='m', ...
                DispXmin=-8, FigVisible=false);
            self.verifyLength(self.fig_hand, 1);
            self.verifyLength(findobj(self.fig_hand, Type='axes'), 6);
            names  = ["rejected", "accepted"];
            left   = zeros(3, 2);
            bottom = zeros(3, 2);
            for i = 1:3
                for j = 1:2
                    label = "Channel " + i + " " + names(j);
                    line = findobj(self.fig_hand, Type='line', DisplayName=label);
                    self.assertLength(line, 1);
                    self.verifyEqual(line.LineStyle, '-');
                    self.verifyEqual(line.YData, data(i, self.cats == names(j)));
                    this_axes = ancestor(line, 'axes');
                    self.verifyLength(findobj(this_axes, Type='line'), 1);
                    self.verifyEqual(this_axes.YLabel.String, ['Channel ',int2str(i),' [m]']);
                    self.verifyEqual(this_axes.XLim(1), -8);
                    left(i, j)   = this_axes.Position(1);
                    bottom(i, j) = this_axes.Position(2);
                end
            end
            % one row per channel and one column per category
            self.verifyEqual(left, repmat(left(1, :), 3, 1), AbsTol=1e-6);
            self.verifyEqual(bottom, repmat(bottom(:, 1), 1, 2), AbsTol=1e-6);
            self.verifyGreaterThan(left(1, 2), left(1, 1));
            self.verifyLessThan(diff(bottom(:, 1)), 0);
            % the first category also has the full underlying line, so the limits need to include all of it
            line = findobj(self.fig_hand, Type='line', DisplayName='Channel 1 rejected');
            this_axes = ancestor(line, 'axes');
            self.verifyLength(findall(this_axes, Type='line'), 2);
            self.verifyGreaterThan(this_axes.YLim(2), max(data(1, :)));
        end

        function test_single_lines_figures(self)
            data = [self.data; self.data / 2];
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, data, self.cats, ...
                CatNames=self.cat_names, SingleLines=true, MakeSubplots=false, ShowRms=false, ...
                DispXmin=-8, YLims=[-20 20], FigVisible=false);
            exp = ["Channel 1 rejected", "Channel 1 accepted", "Channel 2 rejected", "Channel 2 accepted"];
            self.assertLength(self.fig_hand, 4);
            for i = 1:4
                self.verifyEqual(self.get_labels(self.fig_hand(i)), exp(i));
                self.verifyEqual(string(self.fig_hand(i).Name), self.description + " " + exp(i));
                this_axes = findobj(self.fig_hand(i), Type='axes');
                self.verifyEqual(this_axes.XLim(1), -8);
                self.verifyEqual(this_axes.YLim, [-20 20]);
                self.verifyNotEmpty(findobj(self.fig_hand(i), Type='legend'));
            end
        end

        function test_single_lines_all_options(self)
            data = [self.data; self.data / 2];
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, data, self.cats, ...
                SingleLines=true, MakeSubplots=true, UseMean=true, PlotZero=true, Units='m', ...
                SecondUnits={'mm', 1000}, LabelVertLines=true, FigVisible=false);
            self.verifyLength(findall(self.fig_hand, Type='constantline'), 8);
        end

        function test_single_lines_plot_zero(self)
            self.fig_hand = matspace.plotting.make_categories_plot(self.description, self.time, self.data + 100, self.cats, ...
                SingleLines=true, PlotZero=true, FigVisible=false);
            all_axes = findobj(self.fig_hand, Type='axes');
            self.verifyLength(all_axes, 2);
            for i = 1:length(all_axes)
                self.verifyLessThanOrEqual(all_axes(i).YLim(1), 0);
                self.verifyGreaterThan(all_axes(i).YLim(2), 100);
            end
        end

        function test_bad_elements(self)
            self.verifyError(@() matspace.plotting.make_categories_plot(self.description, self.time, self.data, self.cats, ...
                Elements=["a", "b", "c", "d"], FigVisible=self.fig_visible), 'matspace:plotting:SizeMismatch');
        end
    end
end