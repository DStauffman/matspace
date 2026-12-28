classdef test_get_prn_bits < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the get_prn_bits function with the following cases:
    %     Spot check
    %     No errors
    %     Bad satellite number

    methods (Test)
        function test_spot_check(self)
            [b1, b2] = matspace.gps.get_prn_bits(19);
            self.verifyEqual(b1, 3);
            self.verifyEqual(b2, 6);
        end

        function test_no_errors(self)
            for i = 1:37
                [b1, b2] = matspace.gps.get_prn_bits(i);
                self.verifyTrue(ismember(b1, 1:10));
                self.verifyTrue(ismember(b2, 1:10));
            end
        end

        function test_bad_sat(self)
            self.verifyError(@() matspace.gps.get_prn_bits(38), 'MATLAB:validators:mustBeMember');
        end
    end
end