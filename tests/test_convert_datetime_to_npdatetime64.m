classdef test_convert_datetime_to_npdatetime64 < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the convert_datetime_to_npdatetime64 function with the following cases:
    %     Nominal

    methods (Test)
        function test_nominal(self)
            date = datetime(2020, 10, 1, 12, 34, 56, 0.789, TimeZone='UTC'); % 789 microseconds
            out = matspace.time.convert_datetime_to_npdatetime64(date);
            self.verifyEqual(out, int64(1601555696000789000));
        end
    end
end