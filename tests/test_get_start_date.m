classdef test_get_start_date < matlab.unittest.TestCase

    % Tests the get_start_date function with the following cases:
    %     Datetime
    %     Date vector
    %     Date number
    %     No date
    %     Time zone

    methods (Test)
        function test_datetime(self)
            out = matspace.plotting.get_start_date(datetime(2020, 1, 2, 3, 4, 5));
            self.verifyEqual(out, '  t(0) = 02-Jan-2020 03:04:05 Z');
        end

        function test_datevec(self)
            out = matspace.plotting.get_start_date([2020 1 2 3 4 5]);
            self.verifyEqual(out, '  t(0) = 02-Jan-2020 03:04:05 Z');
        end

        function test_datenum(self)
            out = matspace.plotting.get_start_date(datenum(2020, 1, 2, 12, 0, 0)); %#ok<DATNM>
            self.verifyEqual(out, '  t(0) = 02-Jan-2020 12:00:00 Z');
        end

        function test_no_date(self)
            self.verifyEqual(matspace.plotting.get_start_date([]), '');
            self.verifyEqual(matspace.plotting.get_start_date(NaT), '');
        end

        function test_time_zone(self)
            out = matspace.plotting.get_start_date(datetime(2020, 1, 2, 3, 4, 5, TimeZone='UTC'));
            self.verifyEqual(out, '  t(0) = 02-Jan-2020 03:04:05 Z');
            out = matspace.plotting.get_start_date(datetime(2020, 1, 2, 3, 4, 5, TimeZone='America/Denver'));
            self.verifyEqual(out, '  t(0) = 02-Jan-2020 10:04:05 Z');
        end
    end
end