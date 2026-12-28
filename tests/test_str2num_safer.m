classdef test_str2num_safer < matlab.unittest.TestCase

    % Tests the str2num_safer function with the following cases:
    %     Numbers
    %     Multiplication
    %     Not allowed
    %     Invalid expressions

    methods (Test)
        function test_numbers(self)
            self.verifyEqual(matspace.utils.str2num_safer('60'), 60);
            self.verifyEqual(matspace.utils.str2num_safer('-1.5e3'), -1500);
        end

        function test_multiplication(self)
            self.verifyEqual(matspace.utils.str2num_safer('30*3600'), 108000);
            self.verifyEqual(matspace.utils.str2num_safer('0.5*4*3'), 6);
        end

        function test_not_allowed(self)
            self.verifyEqual(matspace.utils.str2num_safer('rm -rf *'), nan);
            self.verifyEqual(matspace.utils.str2num_safer('pi*2'), nan);
        end

        function test_invalid(self)
            self.verifyEqual(matspace.utils.str2num_safer(''), nan);
            self.verifyEqual(matspace.utils.str2num_safer('3*'), nan);
            self.verifyEqual(matspace.utils.str2num_safer('*'), nan);
        end
    end
end