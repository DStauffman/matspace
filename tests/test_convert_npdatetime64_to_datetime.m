classdef test_convert_npdatetime64_to_datetime < matlab.unittest.TestCase

    % Tests the convert_npdatetime64_to_datetime function with the following cases:
    %     Nominal
    %     All units
    %     Before 1970
    %     Round trip
    %     Bad units

    properties (TestParameter)
        % units, seconds since 1970 and the number of units that is
        units = struct(W={{'W', 1209600, 2}}, D={{'D', 172800, 2}}, h={{'h', 7200, 2}}, m={{'m', 120, 2}}, ...
            s={{'s', 2, 2}}, ms={{'ms', 0.002, 2}}, us={{'us', 2e-6, 2}}, ns={{'ns', 2e-9, 2}}, ...
            ps={{'ps', 2e-3, 2e9}}, fs={{'fs', 2e-3, 2e12}}, as={{'as', 2e-3, 2e15}});
    end

    methods (Test)
        function test_nominal(self)
            out = matspace.time.convert_npdatetime64_to_datetime(int64(1601555696000789000));
            self.verifyEqual(out, datetime(2020, 10, 1, 12, 34, 56, 0.789, TimeZone='UTC'));
        end

        function test_units(self, units)
            exp = datetime(1970, 1, 1, TimeZone='UTC') + seconds(units{2});
            for value = {units{3}, int64(units{3})}
                out = matspace.time.convert_npdatetime64_to_datetime(value{1}, Units=units{1});
                self.verifyLessThan(abs(seconds(out - exp)), 1e-10);
            end
        end

        function test_before_1970(self)
            out = matspace.time.convert_npdatetime64_to_datetime([-1 0 1], Units='D');
            self.verifyEqual(out, datetime(1970, 1, [0 1 2], TimeZone='UTC'));
        end

        function test_round_trip(self, units)
            value = int64(units{3}) * int64([-2 0 3]);
            out = matspace.time.convert_npdatetime64_to_datetime(value, Units=units{1});
            self.verifyEqual(matspace.time.convert_datetime_to_npdatetime64(out, Units=units{1}), value);
        end

        function test_bad_units(self)
            self.verifyError(@() matspace.time.convert_npdatetime64_to_datetime(1, Units='M'), 'matspace:time:NotImplemented');
            self.verifyError(@() matspace.time.convert_npdatetime64_to_datetime(1, Units='bad'), 'matspace:time:BadUnits');
        end
    end
end