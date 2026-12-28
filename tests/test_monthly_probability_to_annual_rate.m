classdef test_monthly_probability_to_annual_rate < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the monthly_probability_to_annual_rate function with the following cases:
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
            self.x = 0:0.01:0.05; % monthly probability
            self.y = -log(1 - self.x) * 12; % annual rate
        end
    end

    methods (Test)
        function test_conversion(self)
            self.verifyEqual(matspace.stats.monthly_probability_to_annual_rate(self.x), self.y, AbsTol=1e-12);
        end

        function test_scalar(self)
            self.verifyEqual(matspace.stats.monthly_probability_to_annual_rate(self.x(5)), self.y(5), AbsTol=1e-12);
            self.verifyEqual(matspace.stats.monthly_probability_to_annual_rate(0), 0);
        end

        function test_lt_zero(self)
            self.verifyError(@() matspace.stats.monthly_probability_to_annual_rate([0 0.5 -1]), 'matspace:stats:BadProbability');
        end

        function test_gt_one(self)
            self.verifyError(@() matspace.stats.monthly_probability_to_annual_rate([0 0.5 1.5]), 'matspace:stats:BadProbability');
        end

        function test_circular(self)
            out = matspace.stats.monthly_probability_to_annual_rate(self.x);
            self.verifyEqual(matspace.stats.annual_rate_to_monthly_probability(out), self.x, AbsTol=1e-12);
        end

        function test_alias(self)
            self.verifyEqual(matspace.stats.mp2ar(self.x), self.y, AbsTol=1e-12);
        end

        function test_nan(self)
            out = matspace.stats.monthly_probability_to_annual_rate([0 nan]);
            self.verifyEqual(out, [0 nan]);
        end
    end
end