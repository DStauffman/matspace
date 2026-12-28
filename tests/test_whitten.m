classdef test_whitten < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the whitten function with the following cases:
    %     Nominal
    %     Blacken

    methods (Test)
        function test_nominal(self)
            self.verifyEqual(matspace.plotting.whitten([1 0.4 0]), [1 0.58 0.3], AbsTol=1e-14);
        end

        function test_blacken(self)
            color = matspace.plotting.whitten([1 0.4 0 0.5], 0.5, [0 0 0 0]);
            self.verifyEqual(color, [0.5 0.2 0 0.25], AbsTol=1e-14);
        end
    end
end