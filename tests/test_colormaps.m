classdef test_colormaps < matlab.unittest.TestCase

    % Tests all the colormap functions in matspace.plotting.colors with the following cases:
    %     Valid colors
    %     Specified number of colors
    %     Use as a figure colormap
    %
    % Notes:
    %     1.  The colormaps are found automatically, so that any new ones are also tested.

    properties (TestParameter)
        name = test_colormaps.find_colormaps();
    end

    methods (Static)
        function names = find_colormaps()
            % finds everything in the folder other than the functions and classes that are not colormaps
            files = dir(fullfile(matspace.paths.get_root_dir(), '+matspace', '+plotting', '+colors', '*.m'));
            names = erase({files.name}, '.m');
            names = names(~startsWith(names, 'get_') & ~strcmp(names, 'ColorMap'));
        end
    end

    methods (Test)
        function test_colors(self, name)
            colors = feval(['matspace.plotting.colors.', name]);
            self.verifyClass(colors, 'double');
            self.verifySize(colors, [size(colors, 1), 3]);
            self.verifyGreaterThanOrEqual(size(colors, 1), 8);
            self.verifyTrue(all(isfinite(colors), 'all'));
            self.verifyGreaterThanOrEqual(colors, 0);
            self.verifyLessThanOrEqual(colors, 1);
            self.verifyGreaterThan(size(unique(colors, 'rows'), 1), 1);
        end

        function test_num_colors(self, name)
            func = ['matspace.plotting.colors.', name];
            if nargin(func) == 0
                % fixed number of colors, which should all be different
                colors = feval(func);
                self.verifySize(unique(colors, 'rows'), size(colors));
            else
                for num = [2 16 300]
                    self.verifySize(feval(func, num), [num 3]);
                end
            end
        end

        function test_figure(self, name)
            fig = figure(Visible='off');
            self.addTeardown(@() close(fig));
            colors = feval(['matspace.plotting.colors.', name]);
            colormap(fig, colors);
            self.verifyEqual(fig.Colormap, colors);
        end
    end
end