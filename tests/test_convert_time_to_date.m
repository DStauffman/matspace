classdef test_convert_time_to_date < matlab.unittest.TestCase

    % Tests the convert_time_to_date function with the following cases:
    %     Units
    %     Default units
    %     Date vector
    %     Already a date
    %     Empty
    %     Infinite and NaN
    %     Part months
    %     Errors

    properties
        date_zero,
    end

    properties (TestParameter)
        % units and the dates after one and two of them
        units = struct(...
            sec={{'sec', datetime(2020, 1, 31, 0, 0, 1), datetime(2020, 1, 31, 0, 0, 2)}}, ...
            min={{'min', datetime(2020, 1, 31, 0, 1, 0), datetime(2020, 1, 31, 0, 2, 0)}}, ...
            hr={{'hr', datetime(2020, 1, 31, 1, 0, 0), datetime(2020, 1, 31, 2, 0, 0)}}, ...
            day={{'day', datetime(2020, 2, 1), datetime(2020, 2, 2)}}, ...
            month={{'month', datetime(2020, 2, 29), datetime(2020, 3, 31)}});
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.date_zero = datetime(2020, 1, 31);
        end
    end

    methods (Test)
        function test_units(self, units)
            date = matspace.plotting.convert_time_to_date([0 1 2], self.date_zero, units{1});
            self.verifyEqual(date, [self.date_zero, units{2}, units{3}]);
        end

        function test_years(self)
            % uses years of a constant length
            date = matspace.plotting.convert_time_to_date([0 0.5 1], self.date_zero, 'year');
            self.verifyEqual(date, self.date_zero + days(365.2425 * [0 0.5 1]));
        end

        function test_default_units(self)
            date = matspace.plotting.convert_time_to_date([0; 1.5], self.date_zero);
            self.verifyEqual(date, self.date_zero + seconds([0; 1.5]));
        end

        function test_datevec(self)
            date = matspace.plotting.convert_time_to_date(1, [2020 1 31 0 0 0], 'day');
            self.verifyEqual(date, datetime(2020, 2, 1));
        end

        function test_already_date(self)
            date = matspace.plotting.convert_time_to_date(self.date_zero, [], 'sec');
            self.verifyEqual(date, self.date_zero);
        end

        function test_empty(self)
            date = matspace.plotting.convert_time_to_date([], self.date_zero, 'sec');
            self.verifyClass(date, 'datetime');
            self.verifyEmpty(date);
        end

        function test_infinite(self)
            % doesn't need a date_zero for a scalar
            self.verifyEqual(matspace.plotting.convert_time_to_date(inf, []), datetime('inf'));
            self.verifyEqual(matspace.plotting.convert_time_to_date(-inf, []), datetime('-inf'));
            date = matspace.plotting.convert_time_to_date([-inf 0 nan inf], self.date_zero, 'sec');
            self.verifyEqual(date, [datetime('-inf'), self.date_zero, NaT, datetime('inf')]);
        end

        function test_part_months(self)
            % not allowed, as months do not have a constant length
            self.verifyError(@() matspace.plotting.convert_time_to_date(0.5, self.date_zero, 'month'), ?MException);
        end

        function test_errors(self)
            func = @matspace.plotting.convert_time_to_date;
            self.verifyError(@() func(1), 'matspace:plotting:MissingDateZero');
            self.verifyError(@() func(1, []), 'matspace:plotting:MissingDateZero');
            self.verifyError(@() func(1, self.date_zero, 'bad'), 'matspace:plotting:BadTimeUnits');
        end
    end
end