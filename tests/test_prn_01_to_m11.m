classdef test_prn_01_to_m11 < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the prn_01_to_m11 function with the following cases:
    %     Nominal

    methods (Test)
        function test_nominal(self)
            out = matspace.gps.prn_01_to_m11([1 1 1 0 0 1 1]);
            self.verifyEqual(out, [-1 -1 -1 1 1 -1 -1]);
        end
    end
end