classdef test_make_connected_sets < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the make_connected_sets function with the following cases:
    %     Nominal
    %     Color by Quad
    %     Color by Magnitude
    %     Center Origin
    %     Locations of the points and lines
    %     No innovations, and hidden innovations
    %     Colormaps (x3)
    %     Magnitude ratio
    %     Empty points
    %     Quiver (x2)
    %     Existing figure

    properties
        fig_hand,
        description,
        points,
        innovs,
        fig_visible,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig_hand    = gobjects(1, 0);
            self.description = 'Focal Plane Sightings';
            self.points      = 2 * (rand([2, 100]) - 1.0);
            self.innovs      = 0.1 * randn(size(self.points));
            self.fig_visible = false;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig_hand);
        end
    end

    methods
        function [locations, colors] = get_scatter(self)
            % gets the predicted points, or the sightings if there aren't any innovations
            points = findall(self.fig_hand, Type='scatter');
            locations = [points.XData; points.YData];
            colors = points.CData;
        end
    end

    methods (Test)
        function test_nominal(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, ...
                self.innovs, FigVisible=self.fig_visible);
        end

        function test_color_by_direction(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, ...
                self.innovs, ColorBy='direction', FigVisible=self.fig_visible);
        end

        function test_color_by_magnitude(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, ...
                self.innovs, ColorBy="magnitude", FigVisible=self.fig_visible);
        end

        function test_center_origin(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, ...
                self.innovs, CenterOrigin=true, FigVisible=self.fig_visible);
        end

        function test_bad_inputs(self)
            self.verifyError(@() matspace.plotting.make_connected_sets(self.description, self.points, ...
                self.innovs, ColorBy="bad_option", FigVisible=self.fig_visible), 'matspace:plotting:BadColorBy');
        end

        function test_color_by_without_innovs(self)
            self.verifyError(@() matspace.plotting.make_connected_sets(self.description, self.points, [], ...
                ColorBy="direction", FigVisible=self.fig_visible), 'matspace:plotting:BadColorBy');
        end

        function test_locations(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, self.innovs, ...
                Units='mm', FigVisible=self.fig_visible);
            ax = findall(self.fig_hand, Type='axes');
            self.verifyEqual(ax.XLabel.String, 'FP X Loc [mm]');
            sightings = findall(ax, Type='line', DisplayName='Sighting');
            self.verifyEqual([sightings.XData; sightings.YData], self.points);
            predicts = self.points - self.innovs;
            self.verifyEqual(self.get_scatter(), predicts);
            % each sighting is only connected to its own prediction
            lines = findall(ax, Type='line', LineStyle='-');
            self.assertLength(lines, 1);
            gaps = nan(1, 100);
            self.verifyEqual(lines.XData, reshape([self.points(1, :); predicts(1, :); gaps], 1, []));
            self.verifyEqual(lines.YData, reshape([self.points(2, :); predicts(2, :); gaps], 1, []));
        end

        function test_no_innovs(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, [], FigVisible=self.fig_visible);
            ax = findall(self.fig_hand, Type='axes');
            self.verifyEqual(ax.Title.String, self.description);
            self.verifyEqual(self.get_scatter(), self.points);
            self.verifyEmpty(findall(ax, Type='line'));
        end

        function test_hide_innovs(self)
            % can still color by the innovations
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, self.innovs, ...
                HideInnovs=true, ColorBy='direction', LegendLoc='none', FigVisible=self.fig_visible);
            [locations, colors] = self.get_scatter();
            self.verifyEqual(locations, self.points);
            self.verifySize(colors, [100 3]);
            self.verifyEmpty(findall(self.fig_hand, Type='line'));
            self.verifyLength(findall(self.fig_hand, Type='colorbar'), 1);
            self.verifyEmpty(findall(self.fig_hand, Type='legend'));
        end

        function test_colormaps(self)
            % either a color, or the first color from the colormap
            colors = matspace.plotting.colors.get_xkcd_colors();
            tab10 = matspace.plotting.colors.tab10();
            for args = {{[], colors.blue}, {colors.green, colors.green}, {spring(8), [1 0 1]}, ...
                    {matspace.plotting.colors.ColorMap(tab10), tab10(1, :)}}
                self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points(:, 1:4), ...
                    self.innovs(:, 1:4), ColorMap=args{1}{1}, FigVisible=self.fig_visible);
                [~, color] = self.get_scatter();
                self.verifyEqual(color, args{1}{2}, AbsTol=1e-12);
                close(self.fig_hand);
                self.fig_hand = gobjects(1, 0);
            end
        end

        function test_colormaps_by_color(self)
            % any type of colormap can be used for the innovations
            for color_by = ["direction", "magnitude"]
                for color_map = {spring(8), matspace.plotting.colors.ColorMap(spring(256))}
                    self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, self.innovs, ...
                        ColorBy=color_by, ColorMap=color_map{1}, FigVisible=self.fig_visible);
                    [~, colors] = self.get_scatter();
                    % red is always one in this colormap
                    self.verifyEqual(colors(:, 1), ones(100, 1));
                    close(self.fig_hand);
                    self.fig_hand = gobjects(1, 0);
                end
            end
        end

        function test_direction_limits(self)
            % exactly -180 degrees is at the start of the colormap
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, zeros(2, 2), [-1 -1; -0 0], ...
                ColorBy='direction', FigVisible=self.fig_visible);
            [~, colors] = self.get_scatter();
            color_map = hsv(256);
            self.verifyEqual(colors, color_map([1 end], :), AbsTol=1e-12);
        end

        function test_mag_ratio(self)
            innovs = [3 6 nan 30 9; 4 8 0 40 12];
            for args = {{[], 50}, {1, 50}, {0.75, 15}, {0.5, 10}, {0, 5}}
                self.fig_hand = matspace.plotting.make_connected_sets(self.description, zeros(2, 5), innovs, ...
                    ColorBy='magnitude', MagRatio=args{1}{1}, Units='m', LegendScale='milli', FigVisible=self.fig_visible);
                bar = findall(self.fig_hand, Type='colorbar');
                self.verifyEqual(bar.Label.String, 'Innovation Magnitude [mm]');
                self.verifyEqual(bar.Limits, [0, 1000 * args{1}{2}], AbsTol=1e-9);
                close(self.fig_hand);
                self.fig_hand = gobjects(1, 0);
            end
        end

        function test_empty(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, zeros(2, 0), zeros(2, 0), ...
                FigVisible=self.fig_visible);
            self.verifyEmpty(self.get_scatter());
        end

        function test_quiver(self)
            self.fig_hand = matspace.plotting.make_connected_sets(self.description, self.points, self.innovs, ...
                AddQuiver=true, QuiverScale=2, FigVisible=self.fig_visible);
            arrows = findall(self.fig_hand, Type='quiver');
            self.assertLength(arrows, 1);
            self.verifyEqual([arrows.UData; arrows.VData], self.innovs);
            self.verifyEqual(arrows.AutoScaleFactor, 2);
        end

        function test_quiver_no_innovs(self)
            self.verifyError(@() matspace.plotting.make_connected_sets(self.description, self.points, [], ...
                AddQuiver=true, FigVisible=self.fig_visible), 'matspace:plotting:NoInnovations');
        end

        function test_fig_ax(self)
            fig = figure(Visible='off');
            ax = axes(fig);
            self.fig_hand = [fig, figure(Visible='off')];
            other = axes(self.fig_hand(2));
            out = matspace.plotting.make_connected_sets(self.description, self.points, self.innovs, ...
                ColorBy='magnitude', FigAx={{fig, ax}});
            self.verifyEqual(out, fig);
            self.verifyEqual(ax.Title.String, [self.description,' (Colored by Magnitude)']);
            self.verifyLength(findall(fig, Type='colorbar'), 1);
            % nothing is added to the current figure
            self.verifyEmpty(findall(self.fig_hand(2), Type='colorbar'));
            self.verifyEmpty(other.Children);
        end
    end
end