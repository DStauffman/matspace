classdef test_histcounts_mex < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the histcounts_mex function with the following cases:
    %     Nominal
    %     Values on the edges
    %     Out of bounds

    methods (Test)
        function test_nominal(self)
            out = matspace.coder.histcounts_mex([0.2 6.4 3.0 1.6 0.5], [0 1 2.5 4 10]);
            self.verifyEqual(out, [2; 1; 1; 1]);
        end

        function test_edges(self)
            out = matspace.coder.histcounts_mex([1 1 2 2 2], 0:3);
            self.verifyEqual(out, [0; 2; 3]);
        end

        function test_out_of_bounds(self)
            % Note: these are ignored to match the built-in function, while the python version raises an error
            out = matspace.coder.histcounts_mex([0.2 6.4 3.0 1.6 0.5], [100 1000]);
            self.verifyEqual(out, 0);
            out = matspace.coder.histcounts_mex([-5 0.5 1.5 25 nan], 0:2);
            self.verifyEqual(out, [1; 1]);
        end
    end
end