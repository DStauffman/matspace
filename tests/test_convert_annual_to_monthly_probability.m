classdef test_convert_annual_to_monthly_probability < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the convert_annual_to_monthly_probability function with the following cases:
    %     Vector
    %     Scalar
    %     Less than zero (error)
    %     Greater than one (error)
    %     There and back
    %     Alias

    properties
        x,
        y,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.x = (0:9) / 1000; % monthly
            self.y = self.x; % annual
            for i = 2:12
                self.y = 1 - (1 - self.y) .* (1 - self.x);
            end
        end
    end

    methods (Test)
        function test_conversion(self)
            self.verifyEqual(matspace.stats.convert_annual_to_monthly_probability(self.y), self.x, AbsTol=1e-12);
        end

        function test_scalar(self)
            self.verifyEqual(matspace.stats.convert_annual_to_monthly_probability(self.y(5)), self.x(5), AbsTol=1e-12);
            self.verifyEqual(matspace.stats.convert_annual_to_monthly_probability(0), 0);
            self.verifyEqual(matspace.stats.convert_annual_to_monthly_probability(1), 1);
        end

        function test_lt_zero(self)
            self.verifyError(@() matspace.stats.convert_annual_to_monthly_probability([0 0.5 -1]), 'matspace:stats:BadProbability');
        end

        function test_gt_one(self)
            self.verifyError(@() matspace.stats.convert_annual_to_monthly_probability([0 0.5 1.5]), 'matspace:stats:BadProbability');
        end

        function test_circular(self)
            out = matspace.stats.convert_annual_to_monthly_probability(self.y);
            self.verifyEqual(matspace.stats.convert_monthly_to_annual_probability(out), self.y, AbsTol=1e-12);
        end

        function test_alias(self)
            self.verifyEqual(matspace.stats.ca2mp(self.y), self.x, AbsTol=1e-12);
        end

        function test_nan(self)
            out = matspace.stats.convert_annual_to_monthly_probability([0 nan]);
            self.verifyEqual(out, [0 nan]);
        end
    end
end