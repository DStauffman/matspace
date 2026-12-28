classdef test_convert_posix_to_datetime < matlab.unittest.TestCase

    % Tests the convert_posix_to_datetime function with the following cases:
    %     Nominal
    %     Vectors
    %     Time zone
    %     NaNs

    methods (Test)
        function test_nominal(self)
            out = matspace.time.convert_posix_to_datetime(1770234209);
            self.verifyEqual(out, datetime(2026, 2, 4, 19, 43, 29, TimeZone='UTC'));
            self.verifyEqual(out.TimeZone, 'UTC');
        end

        function test_vector(self)
            exp = datetime(1970, 1, 1, TimeZone='UTC') + seconds([-1.5; 0; 1e9]);
            self.verifyEqual(matspace.time.convert_posix_to_datetime([-1.5; 0; 1e9]), exp);
            self.verifyEqual(matspace.time.convert_posix_to_datetime(int64(5)), exp(2) + seconds(5));
        end

        function test_time_zone(self)
            out = matspace.time.convert_posix_to_datetime(0, TimeZone='America/Denver');
            self.verifyEqual(out, datetime(1969, 12, 31, 17, 0, 0, TimeZone='America/Denver'));
        end

        function test_nans(self)
            self.verifyEqual(isnat(matspace.time.convert_posix_to_datetime([0 nan])), [false true]);
        end
    end
end