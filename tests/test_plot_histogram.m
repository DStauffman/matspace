classdef test_plot_histogram < matlab.unittest.TestCase

    % Tests the plot_histogram function with the following cases:
    %     Nominal
    %     All inputs
    %     Datetimes (nominal, infinite bins, with CDF, normalized spacing)
    %     CDF, including the crossings, rounding, negative data and same axis
    %     Normalized spacing with the CDF
    %     Infinite bins
    %     Existing figure
    %     Unbinned data (nominal, exact counts, normalized spacing, datetimes, nothing in the bins)
    %     Counts on both axes
    %     Fractional counts
    %     Limits
    %     Bad options (error)

    properties
        fig_hand,
        description,
        data,
        bins,
        counts,
        fig_visible,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand = gobjects(1, 0);
            self.description = 'Histogram';
            self.data = [0.5, 3.3, 1.0, 1.5, 1.5, 1.75, 2.5, 2.5];
            self.bins = [0.0, 1.0, 2.0, 3.0, 5.0, 7.0];
            self.counts = [0.1, 0.2, 0.25, 0.15, 0.3];
            self.fig_visible = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function [labels, markers] = get_info(self)
            % gets the legend labels (without the PDF), and the location of each of the markers
            leg = findobj(self.fig_hand, Type='legend');
            labels = string(leg.String);
            self.verifyEqual(labels(1), "PDF");
            labels = labels(2:end);
            lines = [flipud(findall(self.fig_hand, Type='line', Marker='o')); ...
                flipud(findall(self.fig_hand, Type='line', Marker='x'))];
            markers = zeros(length(lines), 2);
            for i = 1:length(lines)
                % scale from 0 to 1
                markers(i, :) = [lines(i).XData, lines(i).YData / lines(i).Parent.YLim(2)];
            end
        end

        function [ax] = check_bars(self, edges, heights)
            % checks the location and height of each bar, and that they are all fully visible
            bars = flipud(findall(self.fig_hand, Type='patch'));
            self.assertLength(bars, length(heights));
            ax = ancestor(bars(1), 'axes');
            for i = 1:length(bars)
                self.verifyEqual(reshape(bars(i).XData([1 2]), 1, []), edges([i i+1]));
                self.verifyEqual(max(bars(i).YData), heights(i));
            end
            self.verifyEqual(ax.XLim, edges([1 end]));
            self.verifyGreaterThan(ax.YLim(2), max(heights));
        end
    end

    methods (Test)
        function test_nominal(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ...
                FigVisible=self.fig_visible);
        end

        function test_with_opts(self)
            opts = matspace.plotting.Opts();
            self.fig_hand = matspace.plotting.plot_histogram(...
                self.description, ...
                self.data, ...
                self.bins, ...
                opts=opts, ...
                color='k', ...
                xlabel='Text', ...
                ylabel='Num', ...
                SecondYLabel='Dist', ...
                FigVisible=self.fig_visible);
        end

        function test_datetimes(self)
            date_zero = datetime(2021, 2, 1);
            data_np = date_zero + seconds(self.data);
            bins_np = date_zero + seconds(self.bins);
            self.fig_hand = matspace.plotting.plot_histogram(self.description, data_np, bins_np, FigVisible=self.fig_visible);
            ax = findall(self.fig_hand, Type='axes');
            self.verifyEqual(ax.XLim, bins_np([1 end]));
            bars = findall(self.fig_hand, Type='patch');
            self.verifyLength(bars, length(self.bins) - 1);
            self.verifyClass(bars(1).XData, 'datetime');
        end

        function test_datetime_infs(self)
            date_zero = datetime(2021, 2, 1, TimeZone='UTC');
            data_np = date_zero + days(self.data);
            bins_np = [datetime(-inf, 1, 1, TimeZone='UTC'), date_zero + days([1 2]), datetime(inf, 1, 1, TimeZone='UTC')];
            self.fig_hand = matspace.plotting.plot_histogram(self.description, data_np, bins_np, FigVisible=self.fig_visible);
            ax = findall(self.fig_hand, Type='axes');
            self.verifyEqual(ax.XLim, [min(data_np), max(data_np)]);
        end

        function test_datetime_cdf(self)
            date_zero = datetime(2021, 2, 1);
            data_np = date_zero + days(self.data);
            bins_np = date_zero + days(self.bins);
            for round_to_bin = [false true]
                self.fig_hand = matspace.plotting.plot_histogram(self.description, data_np, bins_np, ShowCdf=true, ...
                    CdfX=date_zero + days(2), CdfY=0.5, CdfRoundToBin=round_to_bin, FigVisible=self.fig_visible);
                cdf = findall(self.fig_hand, Type='stair');
                self.verifyEqual(cdf.XData(1), bins_np(1));
                self.verifyEqual(cdf.YData([1 end]), [0 cdf.Parent.YLim(2)]);
                leg = findobj(self.fig_hand, Type='legend');
                self.verifyTrue(any(startsWith(leg.String, char(date_zero + days(2)))));
                close(self.fig_hand);
            end
            self.fig_hand = gobjects(1, 0);
        end

        function test_datetime_normalize_spacing(self)
            date_zero = datetime(2021, 2, 1);
            self.fig_hand = matspace.plotting.plot_histogram(self.description, date_zero + days(self.data), ...
                date_zero + days([0.5 1 2 4]), NormalizeSpacing=true, CdfX=date_zero + days(3), FigVisible=self.fig_visible);
            [~, markers] = self.get_info();
            self.verifyEqual(markers, [3.5 0.875], AbsTol=1e-12);
        end

        function test_cdf(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ...
                ShowCdf=true, FigVisible=self.fig_visible);
            self.verifyEqual(self.get_info(), "CDF");
            cdf = findall(self.fig_hand, Type='stair');
            self.verifyEqual(cdf.XData, [0 0.5 1 1.5 1.5 1.75 2.5 2.5 3.3]);
            self.verifyEqual(cdf.YData / cdf.Parent.YLim(2), (0:8) / 8, AbsTol=1e-12);
        end

        function test_cdf_scale(self)
            % the CDF is on the same axes as the bars, and the other scale follows when zooming
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ...
                ShowCdf=true, FigVisible=self.fig_visible);
            ax = findall(self.fig_hand, Type='axes');
            self.verifyLength(ax, 2);
            ax_bars = ancestor(findall(self.fig_hand, Type='stair'), 'axes');
            self.verifyNotEmpty(findall(ax_bars, Type='patch'));
            self.verifyEqual(ax_bars.XLim, [0 7]);
            ax_cdf = ax(ax ~= ax_bars);
            self.verifyEqual(ax_cdf.YLim, [0 100]);
            ylim(ax_bars, ax_bars.YLim / 2);
            drawnow;
            self.verifyEqual(ax_cdf.YLim, [0 50], AbsTol=1e-10);
        end

        function test_cdf_same_axis(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ...
                ShowCdf=true, CdfSameAxis=true, FigVisible=self.fig_visible);
            ax = findall(self.fig_hand, Type='axes');
            self.verifyLength(ax, 1);
            self.verifyEqual(ax.YLim, [0 8]);
            % goes from the bottom to the top of the plot
            cdf = findall(self.fig_hand, Type='stair');
            self.verifyEqual(cdf.YData, 0:8);
        end

        function test_cdf_negative(self)
            % should start at the left side of the plot and never go backwards
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data - 5, self.bins - 5, ...
                ShowCdf=true, FigVisible=self.fig_visible);
            cdf = findall(self.fig_hand, Type='stair');
            self.verifyEqual(cdf.XData(1), -5);
            self.verifyGreaterThanOrEqual(diff(cdf.XData), 0);
        end

        function test_cdf_x(self)
            % percentage of the data that is less than or equal to each value
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ...
                Units='m', CdfX=[-1 2 2.5 6], FigVisible=self.fig_visible);
            [labels, markers] = self.get_info();
            self.verifyEqual(labels, ["-1 m=0%", "2 m=62.5%", "2.5 m=87.5%", "6 m=100%"]);
            self.verifyEqual(markers, [-1 0; 2 0.625; 2.5 0.875; 6 1], AbsTol=1e-12);
        end

        function test_cdf_y(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ...
                CdfY=[0.5 0.6 1], Formatter='%.4g', FigVisible=self.fig_visible);
            [labels, markers] = self.get_info();
            self.verifyEqual(labels, ["50%=1.5", "60%=1.75", "100%=3.3"]);
            self.verifyEqual(markers, [1.5 0.5; 1.75 0.625; 3.3 1], AbsTol=1e-12);
        end

        function test_cdf_round_to_bin(self)
            % uses the next edge
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ShowCdf=true, ...
                CdfX=[1.5 9], CdfY=0.7, CdfRoundToBin=true, FigVisible=self.fig_visible);
            [labels, markers] = self.get_info();
            self.verifyEqual(labels, ["CDF", "1.5=62.5%", "9=100%", "70%=3"]);
            self.verifyEqual(markers, [2 0.625; 7 1; 3 0.875], AbsTol=1e-12);
            cdf = findall(self.fig_hand, Type='stair');
            self.verifyEqual(cdf.XData, self.bins([1 1:end]));
            self.verifyEqual(cdf.YData / cdf.Parent.YLim(2), [0 0.125 0.625 0.875 1 1 1], AbsTol=1e-12);
        end

        function test_normalize_spacing_cdf(self)
            % labels are in the units of the data, but the locations are by bin number, also when not showing the CDF
            bins = [0.5 1 2 4];
            for show_cdf = [true false]
                for round_to_bin = [false true]
                    if round_to_bin
                        exp_labels  = ["3=100%", "50%=2"];
                        exp_markers = [4 1; 3 0.625];
                    else
                        exp_labels  = ["3=87.5%", "50%=1.5"];
                        exp_markers = [3.5 0.875; 2.5 0.5];
                    end
                    if show_cdf
                        exp_labels = ["CDF", exp_labels]; %#ok<AGROW>
                    end
                    self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, bins, ...
                        NormalizeSpacing=true, ShowCdf=show_cdf, CdfX=3, CdfY=0.5, CdfRoundToBin=round_to_bin, ...
                        FigVisible=self.fig_visible);
                    [labels, markers] = self.get_info();
                    self.verifyEqual(labels, exp_labels);
                    self.verifyEqual(markers, exp_markers, AbsTol=1e-12);
                    close(self.fig_hand);
                end
            end
            self.fig_hand = gobjects(1, 0);
        end

        function test_infinite_bins_cdf(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [-inf 1 2 inf], ...
                NormalizeSpacing=true, ShowCdf=true, CdfX=1.5, FigVisible=self.fig_visible);
            [labels, markers] = self.get_info();
            self.verifyEqual(labels, ["CDF", "1.5=50%"]);
            self.verifyEqual(markers, [2.5 0.5], AbsTol=1e-12);
            cdf = findall(self.fig_hand, Type='stair');
            self.verifyEqual(cdf.XData([1 end]), [1 4]);
        end

        function test_infinite_bins_limits(self)
            % infinite edges don't go backwards past the other bins
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [-inf 0 5 inf], ...
                FigVisible=self.fig_visible);
            ax = findall(self.fig_hand, Type='axes');
            self.verifyEqual(ax.XLim, [0 5]);
        end

        function test_not_current_axes(self)
            fig = figure(Visible='off');
            ax = axes(fig);
            self.fig_hand = [fig, figure(Visible='off')];
            other = axes(self.fig_hand(2));
            matspace.plotting.plot_histogram(self.description, self.data, self.bins, FigAx={{fig, ax}});
            self.verifyLength(findall(ax, Type='patch'), length(self.bins) - 1);
            self.verifyEmpty(findall(other, Type='patch'));
        end

        function test_infs(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [-inf -1 0 1 inf], ...
                FigVisible=self.fig_visible);
        end

        function test_int_cats(self)
            data_int = uint32([3, 3, 5, 8, 2, 2, 2]);
            bins_int = uint32([1, 2, 3, 4, 5]);
            self.fig_hand = matspace.plotting.plot_histogram(self.description, data_int, bins_int, ...
                UseExactCounts=true, FigVisible=self.fig_visible);
        end

        function test_string_cats(self)
            data_str = repmat("yes", 1, 10);
            data_str(3) = "no";
            data_str(9) = "no";
            data_str(6) = "unknown";
            bins_str = ["yes", "no"];
            self.fig_hand = matspace.plotting.plot_histogram(self.description, data_str, bins_str, ...
                UseExactCounts=true, FigVisible=self.fig_visible);
        end

        function test_missing_data(self)
            % TODO: make error: self.verifyError(@() matspace.plotting.plot_histogram(self.description, self.data, [3, 10, 15]), '');
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [3, 10, 15], ...
                FigVisible=self.fig_visible);
            self.check_bars([3 10 15 21], [1 0 7]);
            self.verifyLength(findall(self.fig_hand, Type='text', String=' Unbinned Data'), 1);
        end

        function test_missing_normalize_spacing(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [1, 2, 3], ...
                NormalizeSpacing=true, FigVisible=self.fig_visible);
            ax = self.check_bars(1:4, [4 2 2]);
            self.verifyEqual(ax.XTick, [1 2 3 3.5]);
            self.verifyEqual(string(ax.XTickLabel'), ["1", "2", "3", "Unbinned Data"]);
        end

        function test_missing_datetimes(self)
            date_zero = datetime(2021, 2, 1);
            self.fig_hand = matspace.plotting.plot_histogram(self.description, date_zero + seconds(self.data), ...
                date_zero + seconds([1 2 3]), FigVisible=self.fig_visible);
            self.check_bars(date_zero + seconds(1:4), [4 2 2]);
        end

        function test_missing_everything(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [10 11 12], ...
                FigVisible=self.fig_visible);
            self.check_bars(10:13, [0 0 8]);
        end

        function test_missing_cdf(self)
            % the part of the CDF that is in the bins doesn't include the missing data
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [0 1 2], ...
                ShowCdf=true, CdfRoundToBin=true, FigVisible=self.fig_visible);
            self.check_bars(0:3, [1 4 3]);
            cdf = findall(self.fig_hand, Type='stair');
            self.verifyEqual(cdf.YData / cdf.Parent.YLim(2), [0 0.125 0.625 0.625], AbsTol=1e-12);
        end

        function test_missing_exacts(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, [1 1 1 2 3 3 3], ...
                [0 3 6], UseExactCounts=true, FigVisible=self.fig_visible);
            ax = self.check_bars(1:5, [0 3 0 4]);
            self.verifyEqual(ax.XTick, 1.5:4.5);
            self.verifyEqual(string(ax.XTickLabel'), ["0", "3", "6", "Unbinned Data"]);
        end

        function test_counts_replacement1(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, [], self.bins, ...
                counts=self.counts, FigVisible=self.fig_visible);
        end

        function test_counts_replacement2(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, [], self.bins, ...
                counts=self.counts, SecondYLabel='%', ShowCdf=true, CdfRoundToBin=true, FigVisible=self.fig_visible);
        end

        function test_counts_replacement3(self)
            self.verifyError(@() matspace.plotting.plot_histogram(self.description, [], self.bins, ...
                counts=self.counts, ShowCdf=true, FigVisible=self.fig_visible), 'matspace:plotting:CdfNeedsData');
        end

        function test_counts_replacement4(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, [], [-inf 0 inf], ...
                counts=[0.2 0.5 0.3], FigVisible=self.fig_visible);
        end

        function test_bad_data_and_counts(self)
            self.verifyError(@() matspace.plotting.plot_histogram(self.description, [], self.bins, FigVisible=self.fig_visible), 'matspace:plotting:NoData');
            self.verifyError(@() matspace.plotting.plot_histogram(self.description, self.data, self.bins, Counts=self.counts, ...
                FigVisible=self.fig_visible), 'matspace:plotting:DataAndCounts');
        end

        function test_counts(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, Units='m', ...
                FigVisible=self.fig_visible);
            ax = self.check_bars(self.bins, [1 4 2 1 0]);
            self.verifyEqual(string(ax.XLabel.String), "Data [m]");
            % second axis is in percent of the data
            self.verifyEqual(ax.YAxis(2).Limits, [0 1.05*50], AbsTol=1e-12);
        end

        function test_cdf_scalars(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, ShowCdf=true, ...
                CdfX=2, CdfY=0.5, FigVisible=self.fig_visible);
            self.verifyEqual(self.get_info(), ["CDF", "2=62.5%", "50%=1.5"]);
        end

        function test_normalize_spacing(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [0.5 1 2 4], ...
                NormalizeSpacing=true, FigVisible=self.fig_visible);
            ax = self.check_bars(1:4, [1 4 3]);
            self.verifyEqual(ax.XTick, 1:4);
            self.verifyEqual(string(ax.XTickLabel'), ["0.5", "1", "2", "4"]);
        end

        function test_infinite_bins(self)
            % infinite edges use the limits of the data
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, [-inf 1 2 inf], ...
                FigVisible=self.fig_visible);
            self.check_bars([0.5 1 2 3.3], [1 4 3]);
        end

        function test_fractional_counts(self)
            % total is not a whole number
            self.fig_hand = matspace.plotting.plot_histogram(self.description, [], self.bins, Counts=[1.5 3 0 0.4 0.1], ...
                ShowCdf=true, CdfRoundToBin=true, CdfY=1, FigVisible=self.fig_visible);
            self.verifyEqual(self.get_info(), ["CDF", "100%=7"]);
            cdf = findall(self.fig_hand, Type='stair');
            self.verifyEqual(cdf.YData / cdf.Parent.YLim(2), [0 0.3 0.9 0.9 0.98 1 1], AbsTol=1e-12);
        end

        function test_exact_all_binned(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, [3 1 1], [1 3], UseExactCounts=true, ...
                FigVisible=self.fig_visible);
            ax = self.check_bars(1:3, [2 1]);
            self.verifyEqual(ax.XTick, [1.5 2.5]);
            self.verifyEqual(string(ax.XTickLabel'), ["1", "3"]);
        end

        function test_xlim(self)
            self.fig_hand = matspace.plotting.plot_histogram(self.description, self.data, self.bins, XLim=[1 4], ...
                FigVisible=self.fig_visible);
            self.verifyEqual(findall(self.fig_hand, Type='axes').XLim, [1 4]);
        end

        function test_fig_ax(self)
            self.fig_hand = figure(Visible='off');
            subplot(1, 2, 1, Parent=self.fig_hand);
            ax = subplot(1, 2, 2, Parent=self.fig_hand);
            sgtitle(self.fig_hand, 'Overall');
            fig = matspace.plotting.plot_histogram(self.description, self.data, self.bins, FigAx={{self.fig_hand, ax}}, ...
                SkipSetupPlots=true);
            self.verifyEqual(fig, self.fig_hand);
            self.verifyEqual(ax.Title.String, self.description);
            self.verifyEqual(fig.Name, 'Overall');
        end

        function test_bad_kwargs(self)
            self.verifyError(@() matspace.plotting.plot_histogram(self.description, self.data, self.bins, BadOption=true), ...
                'MATLAB:InputParser:UnmatchedParameter');
        end
    end
end