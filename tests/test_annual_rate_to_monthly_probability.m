classdef test_annual_rate_to_monthly_probability < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the annual_rate_to_monthly_probability function with the following cases:
    %     Vector
    %     Scalar
    %     Less than zero (error)
    %     Infinity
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
            self.verifyEqual(matspace.stats.annual_rate_to_monthly_probability(self.y), self.x, AbsTol=1e-12);
        end

        function test_scalar(self)
            self.verifyEqual(matspace.stats.annual_rate_to_monthly_probability(self.y(5)), self.x(5), AbsTol=1e-12);
            self.verifyEqual(matspace.stats.annual_rate_to_monthly_probability(0), 0);
        end

        function test_lt_zero(self)
            self.assumeError(@() matspace.stats.annual_rate_to_monthly_probability([0 0.5 -1]), ?MException, ...
                'Known difference from Python, inputs less than zero are not checked.');
        end

        function test_infinity(self)
            self.verifyEqual(matspace.stats.annual_rate_to_monthly_probability(inf), 1);
        end

        function test_circular(self)
            out = matspace.stats.annual_rate_to_monthly_probability(self.y);
            self.verifyEqual(matspace.stats.monthly_probability_to_annual_rate(out), self.y, AbsTol=1e-12);
        end

        function test_alias(self)
            self.verifyEqual(matspace.stats.ar2mp(self.y), self.x, AbsTol=1e-12);
        end
    end
end