classdef test_make_bar_plot < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the make_bar_plot function with the following cases:
    %     Nominal
    %     Legend scale and colors
    %     Existing figure
    %     Dates
    %     Bad elements (error)
    %     Heights of the bars
    %     Data as columns
    %     Data in cell arrays
    %     Missing data
    %     RMS, with limits, and hidden
    %     Ignoring empty channels
    %     Display limits
    %     Second units
    %     Extra plotter
    %     No data
    %     Channels with different times (error)

    properties
        fig_hand,
        description,
        time,
        data,
        name,
        elements,
        units,
        time_units,
        start_date,
        rms_xmin,
        rms_xmax,
        disp_xmin,
        disp_xmax,
        color_map,
        use_mean,
        plot_zero,
        show_rms,
        ignore_empties,
        legend_loc,
        second_units,
        y_label,
        data_as_rows,
        extra_plotter,
        label_vert_lines,
        fig_ax,
        fig_visible,
        bars = [60 60 70 60 60; 30 30 20 40 30],
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand = gobjects(1, 0);
            self.description      = 'Test vs Time';
            self.time             = 2000:1/12:2005;
            self.data             = rand(5, length(self.time));
            mag                   = sum(self.data, 1);
            self.data             = 100 * self.data ./ mag;
            self.name             = '';
            self.elements         = strings(1, 0);
            self.units            = '%';
            self.time_units       = 'sec';
            self.start_date       = '';
            self.rms_xmin         = -inf;
            self.rms_xmax         = inf;
            self.disp_xmin        = -inf;
            self.disp_xmax        = inf;
            self.color_map        = matspace.plotting.colors.paired();
            self.use_mean         = true;
            self.plot_zero        = false;
            self.show_rms         = true;
            self.ignore_empties   = false;
            self.legend_loc       = 'best';
            self.second_units     = '';
            self.y_label          = '';
            self.data_as_rows     = true;
            self.extra_plotter    = [];
            self.label_vert_lines = true;
            self.fig_ax           = [];
            self.fig_visible = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function plot_bars(self, time, data, varargin)
            % makes the plot, without showing it
            self.fig_hand = matspace.plotting.make_bar_plot(self.description, time, data, varargin{:}, ...
                Units='%', FigVisible=false);
        end

        function check_heights(self, exp)
            % checks the bottom and top of each channel, starting from the bottom of the stack
            groups = findall(self.fig_hand, Type='hggroup');
            self.assertLength(groups, size(exp, 1));
            for i = 1:length(groups)
                patches = findall(groups(i), Type='patch');
                y_data = [patches.YData];
                self.verifyEqual([min(y_data, [], 'all'), max(y_data, [], 'all')], exp(i, :), AbsTol=1e-12);
            end
        end

        function labels = get_labels(self)
            % gets the text in the legend
            labels = strip(string(findobj(self.fig_hand, Type='legend').String));
        end
    end

    methods (Test)
        function test_nominal(self)
            self.fig_hand = matspace.plotting.make_bar_plot(...
                self.description, ...
                self.time, ...
                self.data, ...
                Name=self.name, ...
                Elements=self.elements, ...
                Units=self.units, ...
                TimeUnits=self.time_units, ...
                StartDate=self.start_date, ...
                RmsXmin=self.rms_xmin, ...
                RmsXmax=self.rms_xmax, ...
                DispXmin=self.disp_xmin, ...
                DispXmax=self.disp_xmax, ...
                ColorMap=self.color_map, ...
                UseMean=self.use_mean, ...
                PlotZero=self.plot_zero, ...
                ShowRms=self.show_rms, ...
                IgnoreEmpties=self.ignore_empties, ...
                LegendLoc=self.legend_loc, ...
                SecondUnits=self.second_units, ...
                YLabel=self.y_label, ...
                DataAsRows=self.data_as_rows, ...
                ExtraPlotter=self.extra_plotter, ...
                LabelVertLines=self.label_vert_lines, ...
                FigAx=self.fig_ax, ...
                FigVisible=self.fig_visible);
            self.verifyNotEmpty(self.fig_hand);
        end

        function test_legend_scale(self)
            data = 50 * ones(2, length(self.time));
            self.fig_hand = matspace.plotting.make_bar_plot(self.description, self.time, data, ...
                FigVisible=self.fig_visible);
            leg = findobj(self.fig_hand, Type='legend');
            self.verifyTrue(any(contains(leg.String, 'RMS: 50.000 %')));
            close(self.fig_hand);
            self.fig_hand = matspace.plotting.make_bar_plot(self.description, self.time, data, ...
                LegendScale={'frac', 0.01}, FigVisible=self.fig_visible);
            leg = findobj(self.fig_hand, Type='legend');
            self.verifyTrue(any(contains(leg.String, 'RMS: 0.500 frac')));
        end

        function test_legend_colors(self)
            colors = [1 0 0; 0 1 0; 0 0 1];
            self.fig_hand = matspace.plotting.make_bar_plot(self.description, 1:5, 30 * ones(3, 5), ...
                ColorMap=colors, FigVisible=self.fig_visible);
            % items in the legend are in reverse order, to match how they are stacked
            items = findall(self.fig_hand, Type='area');
            for i = 1:3
                item = items(startsWith({items.DisplayName}, ['Channel ',int2str(i)]) | ...
                    startsWith({items.DisplayName}, [' Channel ',int2str(i)]));
                self.verifyEqual(item.FaceColor, colors(i, :));
            end
            bars = findall(self.fig_hand, Type='patch');
            for i = 1:length(bars)
                channel = round(min(bars(i).YData) / 30) + 1;
                self.verifyEqual(bars(i).FaceColor, colors(channel, :));
            end
        end

        function test_fig_ax(self)
            fig = figure(Visible='off');
            ax = axes(fig);
            self.fig_hand = [fig, figure(Visible='off')];
            other = axes(self.fig_hand(2));
            out = matspace.plotting.make_bar_plot(self.description, 1:5, 50 * ones(2, 5), FigAx={{fig, ax}});
            self.verifyEqual(out, fig);
            self.verifyLength(findall(ax, Type='patch'), 8);
            self.verifyEmpty(findall(other, Type='patch'));
        end

        function test_datetimes(self)
            time = datetime(2020, 1, 1:5);
            self.fig_hand = matspace.plotting.make_bar_plot(self.description, time, 50 * ones(2, 5), ...
                TimeUnits='datetime', FigVisible=self.fig_visible);
            bars = findall(self.fig_hand, Type='patch');
            self.verifyLength(bars, 8);
            all_x = [bars.XData];
            self.verifyClass(all_x, 'datetime');
            self.verifyEqual(min(all_x, [], 'all'), time(1));
            self.verifyEqual(max(all_x, [], 'all'), time(end));
            % check that the axis doesn't go much further than the data
            ax = findall(self.fig_hand, Type='axes');
            self.verifyLessThanOrEqual(ax(1).XLim(2) - ax(1).XLim(1), days(6));
        end

        function test_bad_elements(self)
            self.verifyError(@() matspace.plotting.make_bar_plot(self.description, self.time, self.data, ...
                Elements=["a", "b", "c", "d"], FigVisible=self.fig_visible), 'matspace:plotting:SizeMismatch');
        end

        function test_heights(self)
            self.plot_bars(1:5, self.bars, Elements=["One", "Two"], Name='Test', UseMean=true, LabelVertLines=true);
            self.check_heights([0 70; 60 100]);
            exp = ["Test Two (Mean: 30.000 %)", "Test One (Mean: 62.000 %)", "Mean Start Time", "Mean Stop Time"];
            self.verifyEqual(self.get_labels(), exp);
            ax = ancestor(findall(self.fig_hand, Type='hggroup'), 'axes');
            self.verifyEqual(ax{1}.Title.String, self.description);
            self.verifyEqual(ax{1}.YLim, [0 100]);
        end

        function test_columns(self)
            self.plot_bars(1:5, self.bars', DataAsRows=false);
            self.check_heights([0 70; 60 100]);
        end

        function test_lists(self)
            for time = {1:5, {1:5, 1:5}}
                self.plot_bars(time{1}, {self.bars(1, :), self.bars(2, :)});
                self.check_heights([0 70; 60 100]);
                close(self.fig_hand);
            end
            self.fig_hand = gobjects(1, 0);
        end

        function test_missing_data(self)
            self.bars(1, 3) = nan;
            self.plot_bars(1:5, self.bars, UseMean=true);
            % the second channel is still plotted, but starts from zero at the missing point
            self.check_heights([0 60; 0 100]);
            labels = self.get_labels();
            self.verifyEqual(labels(1:2), ["Channel 2 (Mean: 30.000 %)", "Channel 1 (Mean: 60.000 %)"]);
        end

        function test_rms(self)
            self.plot_bars(0:4, self.bars, RmsXmin=1, RmsXmax=1, LabelVertLines=true);
            exp = ["Channel 2 (RMS: 30.000 %)", "Channel 1 (RMS: 60.000 %)", "RMS Start Time", "RMS Stop Time"];
            self.verifyEqual(self.get_labels(), exp);
        end

        function test_no_rms(self)
            self.plot_bars(1:5, self.bars, ShowRms=false);
            self.verifyEqual(self.get_labels(), ["Channel 2", "Channel 1"]);
        end

        function test_ignore_empties(self)
            self.plot_bars(1:5, [zeros(1, 5); self.bars], IgnoreEmpties=true, ShowRms=false);
            self.verifyEqual(self.get_labels(), ["Channel 3", "Channel 2"]);
            self.check_heights([0 70; 60 100]);
        end

        function test_date_limits(self)
            dates = datetime(2026, 1, 1) + seconds(0:4);
            self.plot_bars(dates, self.bars, TimeUnits='datetime', RmsXmin=dates(3), RmsXmax=dates(3), UseMean=true);
            labels = self.get_labels();
            self.verifyEqual(labels(1:2), ["Channel 2 (Mean: 20.000 %)", "Channel 1 (Mean: 70.000 %)"]);
        end

        function test_limits(self)
            self.plot_bars(0:4, self.bars, DispXmin=1, DispXmax=3, YLims=[10 50], LegendLoc='none');
            ax = findall(self.fig_hand, Type='axes');
            self.verifyEqual(ax.XLim, [1 3]);
            self.verifyEqual(ax.YLim, [10 50]);
            self.verifyEmpty(findobj(self.fig_hand, Type='legend'));
        end

        function test_second_units(self)
            self.plot_bars(1:5, self.bars, SecondUnits={'Fraction', 0.01});
            ax = findall(self.fig_hand, Type='axes');
            self.verifyEqual(ax(1).YAxis(2).Limits, [0 1], AbsTol=1e-12);
        end

        function test_extra_plotter(self)
            self.plot_bars(1:5, self.bars, ExtraPlotter=@(fig, ax) set([fig, ax], Tag='extra'));
            self.verifyEqual(self.fig_hand.Tag, 'extra');
            self.verifyEqual(findall(self.fig_hand, Type='axes').Tag, 'extra');
        end

        function test_no_data(self)
            self.plot_bars(1:5, []);
            self.verifyEmpty(self.fig_hand);
            self.verifyError(@() self.plot_bars(1:5, zeros(2, 5), IgnoreEmpties=true), 'matspace:plotting:NoData');
        end

        function test_different_times(self)
            self.verifyError(@() self.plot_bars({1:5, 1:3}, {self.bars(1, :), self.bars(2, 1:3)}), 'matspace:plotting:SizeMismatch');
            self.verifyError(@() self.plot_bars({1:5, 2:6}, {self.bars(1, :), self.bars(2, :)}), 'matspace:plotting:SizeMismatch');
        end
    end
end