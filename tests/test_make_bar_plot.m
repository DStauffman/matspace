classdef test_make_bar_plot < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the make_bar_plot function with the following cases:
    %     TBD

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
                item = items(startsWith({items.DisplayName}, ['Channel ', int2str(i)]) | ...
                    startsWith({items.DisplayName}, [' Channel ', int2str(i)]));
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
    end
end