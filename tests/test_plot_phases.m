classdef test_plot_phases < matlab.unittest.TestCase

    % Tests the plot_phases function with the following cases:
    %     normal mode
    %     Caveats
    %     Inside Axes
    %     Outside Figure
    %     Classified options with test banner (and replacements)
    %     Bad option (should error)
    %     Only start times
    %     Default colors and no labels
    %     Only one phase
    %     Only start times with dates
    %     Not the current axes

    properties
        fig,
        ax,
        time,
        dates,
        data,
        times,
        times2,
        labels,
        colorlists,
        colors,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = matspace.plotting.private.new_figure(Name='Sine Wave', Visible='off', Theme='light');
            self.ax = axes(self.fig);
            self.time = 0:100;
            self.dates = datetime(2025, 3, 31, 12, 0, 0) + seconds(self.time);
            self.data = cos(self.time/10);
            self.times = [5 20 30 50; 10 30 35 70];
            self.times2 = [60 80 90; 70 85 100];
            self.labels = ["Part 1", "Phase 2", "Watch Out", "Final"];
            self.colorlists = matspace.plotting.colors.get_color_lists();
            self.colors = self.colorlists.quat;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_multi_phases(self)
            % multi phases
            plot(self.ax, self.time, self.data, '.-', DisplayName='Waves');
            matspace.plotting.plot_phases(self.ax, self.times, self.colors, self.labels);
        end

        function test_single_phase(self)
            % single phase, repeated
            plot(self.ax, self.time, self.data, '.-', DisplayName='Waves');
            matspace.plotting.plot_phases(self.ax, self.times2, self.colorlists.default(1, :), 'Monitor');
            legend(self.ax, 'show');
        end

        function test_caveat(self)
            % multi-phases datetime
            plot(self.ax, self.dates, self.data, '.-', DisplayName='Waves');
            time_as_dates = self.dates(1) + seconds(self.times);
            matspace.plotting.plot_phases(self.ax, time_as_dates, self.colors, self.labels);
        end

        function test_strings_and_extra_colors(self)
            % single phase datetime
            plot(self.ax, self.dates, self.data, '.-', DisplayName='Waves');
            time_as_dates = self.dates(1) + seconds(self.times2);
            matspace.plotting.plot_phases(self.ax, time_as_dates, self.colorlists.default(1, :), 'Monitor');
            legend(self.ax, 'show');
        end

        function test_only_start_times(self)
            plot(self.ax, self.time, self.data, '.-', DisplayName='Waves');
            matspace.plotting.plot_phases(self.ax, self.times(1, :), self.colors, self.labels);
            boxes = findobj(self.ax, 'Type', 'Patch');
            % each phase should end when the next one starts
            starts = sort(arrayfun(@(x) min(x.XData), boxes))';
            ends = sort(arrayfun(@(x) max(x.XData), boxes))';
            self.verifyEqual(starts, [5 20 30 50]);
            self.verifyEqual(ends, [20 30 50 100]);
        end

        function test_defaults(self)
            plot(self.ax, self.time, self.data, '.-', DisplayName='Waves');
            matspace.plotting.plot_phases(self.ax, self.times);
            self.verifyLength(findobj(self.ax, 'Type', 'Patch'), 4);
            self.verifyEmpty(findobj(self.ax, 'Type', 'Text'));
        end

        function test_one_phase(self)
            plot(self.ax, self.time, self.data, '.-', DisplayName='Waves');
            matspace.plotting.plot_phases(self.ax, [10; 30], [1 0 0], 'Phase');
            box = findobj(self.ax, 'Type', 'Patch');
            self.verifyLength(box, 1);
            self.verifyEqual([min(box.XData), max(box.XData)], [10 30]);
        end

        function test_date_start_times(self)
            plot(self.ax, self.dates, self.data, '.-', DisplayName='Waves');
            limits = xlim(self.ax);
            starts = self.dates([6 21 61 91]);
            matspace.plotting.plot_phases(self.ax, starts, self.colors, self.labels);
            boxes = flipud(findobj(self.ax, 'Type', 'Patch'));
            self.assertLength(boxes, 4);
            for i = 1:4
                self.verifyEqual(min(boxes(i).XData), starts(i));
            end
            self.verifyEqual(max(boxes(1).XData), starts(2));
            self.verifyEqual(max(boxes(4).XData), limits(2));
            self.verifyEqual(xlim(self.ax), limits);
        end

        function test_not_current_axes(self)
            plot(self.ax, self.time, self.data, '.-', DisplayName='Waves');
            self.fig(2) = figure(Visible='off');
            other = axes(self.fig(2));
            matspace.plotting.plot_phases(self.ax, self.times2, [1 0 0], 'Monitor');
            self.verifyLength(findobj(self.ax, 'Type', 'Patch'), 3);
            self.verifyEmpty(other.Children);
        end
    end
end