classdef test_gamrnd_mex < matlab.unittest.TestCase

    % Tests the gamrnd_mex function with the following cases:
    %     Statistics
    %     Sizes
    %     Matrix inputs
    %     Repeatable
    %     Zero shape
    %     Bad inputs

    properties
        old_stream,
    end

    properties (TestParameter)
        shape = struct(small=0.05, half=0.5, one=1, three=3, large=50);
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
        function test_statistics(self, shape)
            scale = 2;
            r = matspace.coder.gamrnd_mex(shape, scale, 100000, 1);
            self.verifyGreaterThanOrEqual(r, 0);
            self.verifyEqual(mean(r), shape*scale, RelTol=0.05);
            self.verifyEqual(var(r), shape*scale^2, RelTol=0.1);
        end

        function test_sizes(self)
            self.verifySize(matspace.coder.gamrnd_mex(1, 1, 3, 4), [3 4]);
            self.verifySize(matspace.coder.gamrnd_mex(1, 1, 0, 4), [0 4]);
        end

        function test_matrix(self)
            % large shapes have a standard deviation that is small compared to the mean
            shape = 1e8 * [1 2; 3 4];
            scale = [5 6; 7 8];
            self.verifyEqual(matspace.coder.gamrnd_mex(shape, 2, 2, 2), 2*shape, RelTol=0.01);
            self.verifyEqual(matspace.coder.gamrnd_mex(1e8, scale, 2, 2), 1e8*scale, RelTol=0.01);
            self.verifyEqual(matspace.coder.gamrnd_mex(shape, scale, 2, 2), shape.*scale, RelTol=0.01);
        end

        function test_repeatable(self)
            state = RandStream.getGlobalStream().State;
            r1 = matspace.coder.gamrnd_mex(1.5, 2, 4, 5);
            r2 = matspace.coder.gamrnd_mex(1.5, 2, 4, 5);
            stream = RandStream.getGlobalStream();
            stream.State = state;
            self.verifyEqual(matspace.coder.gamrnd_mex(1.5, 2, 4, 5), r1);
            self.verifyNotEqual(r1, r2);
        end

        function test_zero_shape(self)
            self.verifyEqual(matspace.coder.gamrnd_mex(0, 1, 2, 2), zeros(2));
        end

        function test_bad_inputs(self)
            self.verifyEqual(isnan(matspace.coder.gamrnd_mex([1 -1 nan], 1, 1, 3)), [false true true]);
            self.verifyEqual(isnan(matspace.coder.gamrnd_mex(1, [1 -1 nan], 1, 3)), [false true true]);
        end
    end
end