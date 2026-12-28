classdef test_minimize_names < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the minimize_names function with the following cases:
    %     Numbers only
    %     Single name
    %     Same names
    %     Similar names
    %     Almost the same names
    %     Combined numbers
    %     Mixed
    %     Separator
    %     No matches

    methods
        function check(self, names, exp, varargin)
            self.verifyEqual(matspace.plotting.gnds.minimize_names(names, varargin{:}), exp);
        end
    end

    methods (Test)
        function test_nominal(self)
            self.check(["1", "2", "3"], "1,2,3");
            self.check(["11", "12", "13"], "11,12,13");
        end

        function test_single(self)
            self.check("Single Name", "Single Name");
        end

        function test_same_names(self)
            self.check(["Gyro Bias", "Gyro Bias", "Gyro Bias"], "Gyro Bias,,");
        end

        function test_similar_names(self)
            self.check(["Gyro Bias", "Gyro Bias ARW", "Gyro Bias RRW"], "Gyro Bias, ARW, RRW");
        end

        function test_almost_same_names(self)
            self.check(["Attitude X", "Attitude Y", "Attitude Z"], "Attitude X,Y,Z");
        end

        function test_combine(self)
            self.check(["Gyro Bias 1", "Gyro Bias 2", "Gyro Bias 444"], "Gyro Bias 1,2,444");
            self.check(["Gyro Bias 21", "Gyro Bias 22", "Gyro Bias 24"], "Gyro Bias 21,22,24");
        end

        function test_mixed(self)
            self.check(["Gyro Bias 1", "Gyro Bias 2", "Gyro Bias 3", "Gyro Drift 1", "Gyro Drift 5"], ...
                "Gyro Bias 1,Bias 2,Bias 3,Drift 1,Drift 5");
        end

        function test_separator(self)
            self.check(["Gyro Bias 1", "Gyro Bias 2", "Gyro Bias 4", "Gyro Bias 5"], "Gyro Bias 1||2||4||5", Sep="||");
        end

        function test_no_matches(self)
            self.check(["Bias 1", "Scale Factor 2", "Misalignment 3"], "Bias 1, Scale Factor 2, Misalignment 3", Sep=", ");
        end
    end
end