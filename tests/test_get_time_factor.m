classdef test_get_time_factor < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the get_time_factor function with the following cases:
    %     Nominal
    %     Bad units

    methods (Test)
        function test_nominal(self)
            units = {'epoch', 'sec', 'min', 'hr', 'day'};
            mults = [1/400 1 60 3600 86400];
            for i = 1:length(units)
                self.verifyEqual(matspace.plotting.get_time_factor(units{i}), mults(i));
            end
        end

        function test_bad(self)
            self.verifyError(@() matspace.plotting.get_time_factor('bad'), 'MATLAB:validators:mustBeMember');
        end
    end
end