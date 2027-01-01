classdef test_make_time_and_data_lists < matlab.unittest.TestCase

    % Tests the make_time_and_data_lists function with the following cases:
    %     Data as rows
    %     Data as columns
    %     Scalars and vectors
    %     Cell arrays
    %     Dates
    %     No data
    %     Quaternions
    %     Errors

    properties
        func,
        time,
        data,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.func = @matspace.plotting.private.make_time_and_data_lists;
            self.time = 0:3;
            self.data = [1:4; 5:8];
        end
    end

    methods
        function check_error(self, identifier, message, varargin)
            % checks the identifier and the message, as some of the errors share an identifier
            try
                self.func(varargin{:});
                self.verifyFail('Expected an error.');
            catch exception
                self.verifyEqual(exception.identifier, identifier);
                self.verifySubstring(exception.message, message);
            end
        end
    end

    methods (Test)
        function test_rows(self)
            [times, datum] = self.func(self.time, self.data, DataAsRows=true);
            self.verifyEqual(times, {self.time, self.time});
            self.verifyEqual(datum, {1:4, 5:8});
        end

        function test_cols(self)
            [times, datum] = self.func(self.time.', self.data.', DataAsRows=false);
            self.verifyEqual(times, {self.time.', self.time.'});
            self.verifyEqual(datum, {(1:4).', (5:8).'});
        end

        function test_vectors(self)
            [times, datum] = self.func(self.time, 1:4, DataAsRows=true);
            self.verifyEqual(times, {self.time});
            self.verifyEqual(datum, {1:4});
            [times, datum] = self.func(0, [5; 6], DataAsRows=true);
            self.verifyEqual(times, {0, 0});
            self.verifyEqual(datum, {5, 6});
        end

        function test_cell_data(self)
            [times, datum] = self.func(self.time, {1:4, 5:8}, DataAsRows=true);
            self.verifyEqual(times, {self.time, self.time});
            self.verifyEqual(datum, {1:4, 5:8});
        end

        function test_cell_time(self)
            % channels can have different lengths
            [times, datum] = self.func({1:4, 1:2}, {1:4, 5:6}, DataAsRows=true);
            self.verifyEqual(times, {1:4, 1:2});
            self.verifyEqual(datum, {1:4, 5:6});
            [times, datum] = self.func({1:4, 2:5}, self.data, DataAsRows=true);
            self.verifyEqual(times, {1:4, 2:5});
            self.verifyEqual(datum, {1:4, 5:8});
        end

        function test_dates(self)
            dates = datetime(2020, 1, 1:4);
            times = self.func(dates, self.data, DataAsRows=true);
            self.verifyEqual(times, {dates, dates});
        end

        function test_no_data(self)
            for is_quat = [false true]
                for value = {[], {}}
                    [times, datum] = self.func(value{1}, value{1}, DataAsRows=true, IsQuat=is_quat);
                    self.verifyEqual(times, cell(1, 0));
                    self.verifyEqual(datum, cell(1, 0));
                end
            end
        end

        function test_quaternion(self)
            quat = repmat([0; 0; 0.6; 0.8], 1, 3);
            exp  = {[0 0 0], [0 0 0], [0.6 0.6 0.6], [0.8 0.8 0.8]};
            [times, datum] = self.func(1:3, quat, DataAsRows=true, IsQuat=true);
            self.verifyEqual(times, {1:3, 1:3, 1:3, 1:3});
            self.verifyEqual(datum, exp);
            [~, datum] = self.func(1:3, quat.', DataAsRows=false, IsQuat=true);
            self.verifyEqual(datum, cellfun(@transpose, exp, UniformOutput=false));
            [~, datum] = self.func(1:3, exp, DataAsRows=true, IsQuat=true);
            self.verifyEqual(datum, exp);
        end

        function test_quaternion_missing_data(self)
            quat = single([[0.1; 0.2; 0.3; sqrt(0.86)], nan(4, 1), [0; 0; 0; -1]]);
            [~, datum] = self.func(1:3, quat, DataAsRows=true, IsQuat=true);
            self.verifyEqual(vertcat(datum{:}), quat);
        end

        function test_errors(self)
            self.check_error('matspace:BadQuat', 'Must be a 4-element quaternion', 1:4, ones(3, 4), DataAsRows=true, IsQuat=true);
            self.check_error('matspace:BadQuat', 'must be normalized', 1:4, ones(4, 4), DataAsRows=true, IsQuat=true);
            self.check_error('matspace:BadQuat', 'must have the same length', 1:2, {[0 0], [0 0], [0 0], 1}, DataAsRows=true, IsQuat=true);
            self.check_error('matspace:plotting:BadDataSize', 'data_one must be 0d, 1d or 2d', 1:2, ones(2, 2, 2), DataAsRows=true);
            self.check_error('matspace:plotting:SizeMismatch', 'must match the number of data channels, not 1 and 2', {1:4}, self.data, DataAsRows=true);
        end
    end
end