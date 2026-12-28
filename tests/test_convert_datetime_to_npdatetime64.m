classdef test_convert_datetime_to_npdatetime64 < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the convert_datetime_to_npdatetime64 function with the following cases:
    %     Nominal
    %     Whole units
    %     Overflow
    %     Bad units

    methods (Test)
        function test_nominal(self)
            date = datetime(2020, 10, 1, 12, 34, 56, 0.789, TimeZone='UTC'); % 789 microseconds
            out = matspace.time.convert_datetime_to_npdatetime64(date);
            self.verifyEqual(out, int64(1601555696000789000));
        end

        function test_whole_units(self)
            % should give the number of completed units, both before and after 1970 (like numpy)
            func = @matspace.time.convert_datetime_to_npdatetime64;
            date = datetime(1970, 1, 9, 23, 59, 59.9, TimeZone='UTC');
            self.verifyEqual(func(date, Units='W'), int64(1));
            self.verifyEqual(func(date, Units='D'), int64(8));
            self.verifyEqual(func(date, Units='h'), int64(8*24 + 23));
            self.verifyEqual(func(date, Units='m'), int64(9*24*60 - 1));
            self.verifyEqual(func(datetime(1969, 12, 31, 12, 0, 0, TimeZone='UTC'), Units='D'), int64(-1));
        end

        function test_overflow(self)
            date = datetime(2020, 10, 1, TimeZone='UTC');
            self.verifyError(@() matspace.time.convert_datetime_to_npdatetime64(date, Units='ps'), 'matspace:time:Overflow');
        end

        function test_bad_units(self)
            date = datetime(2020, 10, 1, TimeZone='UTC');
            self.verifyError(@() matspace.time.convert_datetime_to_npdatetime64(date, Units='Y'), 'matspace:time:NotImplemented');
            self.verifyError(@() matspace.time.convert_datetime_to_npdatetime64(date, Units='bad'), 'matspace:time:BadUnits');
        end
    end
end