classdef test_rate_to_prob < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the rate_to_prob function with the following cases:
    %     Vector
    %     Scalar
    %     Less than zero (error)
    %     Infinity
    %     There and back

    properties
        time,
        prob,
        rate,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.time = 5;
            self.prob = 0:0.01:1;
            self.rate = [0, -log(1 - self.prob(2:end-1)) / self.time, inf];
        end
    end

    methods (Test)
        function test_conversion(self)
            self.verifyEqual(matspace.stats.rate_to_prob(self.rate, self.time), self.prob, AbsTol=1e-12);
        end

        function test_scalar(self)
            self.verifyEqual(matspace.stats.rate_to_prob(self.rate(21), self.time), self.prob(21), AbsTol=1e-12);
            self.verifyEqual(matspace.stats.rate_to_prob(0), 0);
        end

        function test_lt_zero(self)
            self.verifyError(@() matspace.stats.rate_to_prob([0 0.5 -1]), 'matspace:stats:BadRate');
        end

        function test_infinity(self)
            self.verifyEqual(matspace.stats.rate_to_prob(inf), 1);
        end

        function test_circular(self)
            prob = matspace.stats.rate_to_prob(self.rate, self.time);
            self.verifyEqual(matspace.stats.prob_to_rate(prob, self.time), self.rate, RelTol=1e-10);
        end

        function test_nan(self)
            out = matspace.stats.rate_to_prob([0 nan]);
            self.verifyEqual(out, [0 nan]);
        end
    end
end