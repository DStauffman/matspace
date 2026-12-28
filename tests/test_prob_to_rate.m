classdef test_prob_to_rate < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the prob_to_rate function with the following cases:
    %     Vector
    %     Scalar
    %     Less than zero (error)
    %     Greater than one (error)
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
            self.verifyEqual(matspace.stats.prob_to_rate(self.prob, self.time), self.rate, AbsTol=1e-12);
        end

        function test_scalar(self)
            self.verifyEqual(matspace.stats.prob_to_rate(self.prob(16), self.time), self.rate(16), AbsTol=1e-12);
            self.verifyEqual(matspace.stats.prob_to_rate(1), inf);
            self.verifyEqual(matspace.stats.prob_to_rate(0), 0);
        end

        function test_lt_zero(self)
            self.assumeError(@() matspace.stats.prob_to_rate([0 0.5 -1]), ?MException, ...
                'Known difference from Python, inputs less than zero are not checked.');
        end

        function test_gt_one(self)
            self.assumeError(@() matspace.stats.prob_to_rate([0 0.5 1.5]), ?MException, ...
                'Known difference from Python, probabilities greater than one are not checked.');
        end

        function test_circular(self)
            rate = matspace.stats.prob_to_rate(self.prob, self.time);
            self.verifyEqual(matspace.stats.rate_to_prob(rate, self.time), self.prob, AbsTol=1e-12);
        end
    end
end