classdef test_normrnd_mex < matlab.unittest.TestCase

    % Tests the normrnd_mex function with the following cases:
    %     Statistics
    %     Sizes
    %     Matrix inputs
    %     Repeatable
    %     Bad inputs

    properties
        old_stream,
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
        function test_statistics(self)
            r = matspace.coder.normrnd_mex(5, 3, 100000, 1);
            self.verifyEqual(mean(r), 5, AbsTol=0.05);
            self.verifyEqual(std(r), 3, AbsTol=0.05);
            self.verifyEqual(nnz(abs(r - 5) < 3) / 100000, 0.6827, AbsTol=0.01);
        end

        function test_sizes(self)
            self.verifySize(matspace.coder.normrnd_mex(0, 1, 3, 4), [3 4]);
            self.verifySize(matspace.coder.normrnd_mex(0, 1, 0, 4), [0 4]);
        end

        function test_matrix(self)
            mu = [1 2 3; 4 5 6];
            self.verifyEqual(matspace.coder.normrnd_mex(mu, 0, 2, 3), mu);
            r = matspace.coder.normrnd_mex(mu, 1e-6*mu, 2, 3);
            self.verifyEqual(r, mu, AbsTol=1e-4);
            self.verifyNotEqual(r, mu);
        end

        function test_repeatable(self)
            state = RandStream.getGlobalStream().State;
            r1 = matspace.coder.normrnd_mex(1.5, 2, 4, 5);
            r2 = matspace.coder.normrnd_mex(1.5, 2, 4, 5);
            stream = RandStream.getGlobalStream();
            stream.State = state;
            self.verifyEqual(matspace.coder.normrnd_mex(1.5, 2, 4, 5), r1);
            self.verifyNotEqual(r1, r2);
        end

        function test_bad_sigma(self)
            r = matspace.coder.normrnd_mex(0, [1 -1], 1, 2);
            self.verifyEqual(isnan(r), [false true]);
        end
    end
end