classdef test_ColorMap < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the ColorMap function with the following cases:
    %     Nominal
    %     No inputs
    %     Existing ColorMap
    %     Holding at the last color
    %     Wrapping back to the first color
    %     Specific colormaps

    properties
        rgb,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.rgb = [1 0 0; 0 0.5 0; 0 0 1];
        end
    end

    methods (Test)
        function test_nominal(self)
            cmap = matspace.plotting.colors.paired();
            cm = matspace.plotting.colors.ColorMap(cmap);
            for i = 1:5
                self.verifyEqual(cm.get_color(i), cmap(i, :));
            end
        end

        function test_no_inputs(self)
            cm = matspace.plotting.colors.ColorMap();
            self.verifySize(cm.get_color(1), [1 3]);
        end

        function test_existing_colormap(self)
            cm = matspace.plotting.colors.ColorMap(matspace.plotting.colors.ColorMap(self.rgb));
            for i = 1:3
                self.verifyEqual(cm.get_color(i), self.rgb(i, :));
            end
        end

        function test_hold(self)
            cm = matspace.plotting.colors.ColorMap(self.rgb);
            self.verifyEqual(cm.get_color(12), self.rgb(3, :));
        end

        function test_wrap(self)
            cm = matspace.plotting.colors.ColorMap(self.rgb, Last='wrap');
            self.verifyEqual(cm.get_color(3), self.rgb(3, :));
            self.verifyEqual(cm.get_color(4), self.rgb(1, :));
            self.verifyEqual(cm.get_color(6), self.rgb(3, :));
        end

        function test_specific_cmaps(self)
            cm = matspace.plotting.colors.ColorMap(matspace.plotting.colors.viridis(256));
            self.verifyEqual(cm.get_color(86), [0.190631 0.407061 0.556089], AbsTol=1e-6);
            cm = matspace.plotting.colors.ColorMap(matspace.plotting.colors.tab10());
            self.verifyEqual(cm.get_color(2), [1 0.4980392156862745 0.054901960784313725], AbsTol=1e-12);
        end

        function test_bad_inputs(self)
            self.verifyError(@() matspace.plotting.colors.ColorMap('bad'), 'matspace:plotting:BadColorMap');
            self.verifyError(@() matspace.plotting.colors.ColorMap(self.rgb, Last='bad'), 'MATLAB:validators:mustBeMember');
        end
    end
end