classdef test_convert_time_units < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the convert_time_units function with the following cases:
    %     Seconds
    %     Minutes
    %     Hours
    %     Days
    %     Bad units

    methods (Test)
        function test_sec(self)
            import matspace.plotting.convert_time_units
            self.verifyEqual(convert_time_units(3600, 'sec', 'sec'), 3600);
            self.verifyEqual(convert_time_units(3600, 'sec', 'min'), 60);
            self.verifyEqual(convert_time_units(3600, 'sec', 'hr'), 1);
            self.verifyEqual(convert_time_units(3600, 'sec', 'day'), 1/24, AbsTol=1e-12);
        end

        function test_min(self)
            import matspace.plotting.convert_time_units
            self.verifyEqual(convert_time_units(100, 'min', 'sec'), 6000);
            self.verifyEqual(convert_time_units(100, 'min', 'min'), 100);
            self.verifyEqual(convert_time_units(100, 'min', 'hr'), 5/3, AbsTol=1e-12);
            self.verifyEqual(convert_time_units(100, 'min', 'day'), 5/3/24, AbsTol=1e-12);
        end

        function test_hr(self)
            import matspace.plotting.convert_time_units
            self.verifyEqual(convert_time_units(2.5, 'hr', 'sec'), 2.5*3600);
            self.verifyEqual(convert_time_units(2.5, 'hr', 'min'), 2.5*60);
            self.verifyEqual(convert_time_units(2.5, 'hr', 'hr'), 2.5);
            self.verifyEqual(convert_time_units(2.5, 'hr', 'day'), 2.5/24, AbsTol=1e-12);
        end

        function test_day(self)
            import matspace.plotting.convert_time_units
            self.verifyEqual(convert_time_units(1.5, 'day', 'sec'), 1.5*86400);
            self.verifyEqual(convert_time_units(1.5, 'day', 'min'), 2160);
            self.verifyEqual(convert_time_units(1.5, 'day', 'hr'), 36);
            self.verifyEqual(convert_time_units(1.5, 'day', 'day'), 1.5);
        end

        function test_bad(self)
            self.verifyError(@() matspace.plotting.convert_time_units(1, 'sec', 'bad'), 'MATLAB:validators:mustBeMember');
        end
    end
end