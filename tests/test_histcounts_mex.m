classdef test_histcounts_mex < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the histcounts_mex function with the following cases:
    %     Nominal
    %     Values on the edges

    methods (Test)
        function test_nominal(self)
            out = matspace.coder.histcounts_mex([0.2 6.4 3.0 1.6 0.5], [0 1 2.5 4 10]);
            self.verifyEqual(out, [2; 1; 1; 1]);
        end

        function test_edges(self)
            out = matspace.coder.histcounts_mex([1 1 2 2 2], 0:3);
            self.verifyEqual(out, [0; 2; 3]);
        end
    end
end