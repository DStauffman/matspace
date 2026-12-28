classdef test_generate_prn < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the generate_prn function with the following cases:
    %     All PRNs

    methods (Test)
        function test_nominal(self)
            for i = 1:37
                prn = matspace.gps.generate_prn(i);
                self.verifySize(prn, [1 1023]);
                self.verifyTrue(all(prn == 0 | prn == 1));
            end
        end
    end
end