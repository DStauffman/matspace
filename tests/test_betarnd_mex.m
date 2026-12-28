classdef test_betarnd_mex < matlab.unittest.TestCase

    % Tests the betarnd_mex function with the following cases:
    %     Statistics
    %     Sizes
    %     Matrix inputs
    %     Repeatable
    %     Very small parameters
    %     Bad inputs

    properties
        old_stream,
    end

    properties (TestParameter)
        params = struct(uniform=[1 1], nominal=[2 3], half=[0.5 0.5], small=[0.01 0.03], large=[50 10]);
    end

    methods (TestMethodSetup)
        function initialize(self)
            % use a fixed seed, so that the statistics are always the same
            self.old_stream = RandStream.setGlobalStream(RandStream('mt19937ar', Seed=0));
        end
    end

    methods (TestMethodTeardown)
        function restore(self)
            RandStream.setGlobalStream(self.old_stream);
        end
    end

    methods (Test)
        function test_statistics(self, params)
            a = params(1);
            b = params(2);
            r = matspace.coder.betarnd_mex(a, b, 100000, 1);
            self.verifyGreaterThanOrEqual(r, 0);
            self.verifyLessThanOrEqual(r, 1);
            self.verifyEqual(mean(r), a/(a + b), AbsTol=0.01);
            self.verifyEqual(var(r), a*b/((a + b)^2 * (a + b + 1)), AbsTol=0.005);
        end

        function test_very_small(self)
            % both gamma values are usually zero here, leaving values of zero or one with a mean of a/(a + b)
            r = matspace.coder.betarnd_mex(1e-4, 3e-4, 100000, 1);
            self.verifyFalse(any(isnan(r)));
            self.verifyEqual(mean(r), 0.25, AbsTol=0.01);
            r = matspace.coder.betarnd_mex(1e-4, 3e-4, 1000, 100);
            self.verifyFalse(any(isnan(r), 'all'));
            self.verifyEqual(mean(r, 'all'), 0.25, AbsTol=0.01);
        end

        function test_sizes(self)
            self.verifySize(matspace.coder.betarnd_mex(1, 1, 3, 4), [3 4]);
            self.verifySize(matspace.coder.betarnd_mex(1, 1, 0, 4), [0 4]);
        end

        function test_matrix(self)
            % large parameters have a small standard deviation
            a = 1e8 * [1 2; 3 4];
            b = 1e8 * [4 3; 2 2];
            self.verifyEqual(matspace.coder.betarnd_mex(a, b, 2, 2), a ./ (a + b), AbsTol=0.01);
            self.verifyEqual(matspace.coder.betarnd_mex(a, 1e8, 2, 2), a ./ (a + 1e8), AbsTol=0.01);
            self.verifyEqual(matspace.coder.betarnd_mex(1e8, b, 2, 2), 1e8 ./ (1e8 + b), AbsTol=0.01);
        end

        function test_small_matrix(self)
            % each column has a different probability
            a = repmat([1e-5 3e-5], 50000, 1);
            r = matspace.coder.betarnd_mex(a, 1e-5, 50000, 2);
            self.verifyEqual(mean(r), [0.5 0.75], AbsTol=0.02);
        end

        function test_repeatable(self)
            state = RandStream.getGlobalStream().State;
            r1 = matspace.coder.betarnd_mex(1.5, 2, 4, 5);
            r2 = matspace.coder.betarnd_mex(1.5, 2, 4, 5);
            stream = RandStream.getGlobalStream();
            stream.State = state;
            self.verifyEqual(matspace.coder.betarnd_mex(1.5, 2, 4, 5), r1);
            self.verifyNotEqual(r1, r2);
        end

        function test_bad_inputs(self)
            self.verifyEqual(isnan(matspace.coder.betarnd_mex([1 -1 nan], 1, 1, 3)), [false true true]);
            self.verifyEqual(isnan(matspace.coder.betarnd_mex(1, [1 -1 nan], 1, 3)), [false true true]);
            self.verifyEqual(matspace.coder.betarnd_mex(0, 0, 1, 2), [nan nan]);
        end
    end
end