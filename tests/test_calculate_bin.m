classdef test_calculate_bin < matlab.unittest.TestCase

    % Tests the calculate_bin function with the following cases:
    %     Nominal
    %     Zero probabilities
    %     Column distribution
    %     No points
    %     Bad distribution

    properties
        old_stream,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.old_stream = RandStream.setGlobalStream(RandStream('mt19937ar', Seed=0));
        end
    end

    methods (TestMethodTeardown)
        function restore(self)
            RandStream.setGlobalStream(self.old_stream);
        end
    end

    methods (Test)
        function test_nominal(self)
            dist = [0.5 0.3 0.2];
            bin = matspace.utils.calculate_bin(100000, dist);
            self.verifySize(bin, [100000 1]);
            self.verifyEqual(unique(bin), [1; 2; 3]);
            % the standard deviation of these is less than 0.0016
            self.verifyEqual(histcounts(bin, 0.5:3.5) / 100000, dist, AbsTol=0.01);
        end

        function test_zero_probability(self)
            bin = matspace.utils.calculate_bin(1000, [0 0.5 0 0.5]);
            self.verifyEqual(unique(bin), [2; 4]);
        end

        function test_column(self)
            stream = RandStream.getGlobalStream();
            state = stream.State;
            bin1 = matspace.utils.calculate_bin(100, [0.5 0.3 0.2]);
            stream.State = state;
            bin2 = matspace.utils.calculate_bin(100, [0.5; 0.3; 0.2]);
            self.verifyEqual(bin1, bin2);
        end

        function test_no_points(self)
            self.verifyEmpty(matspace.utils.calculate_bin(0, [0.5 0.5]));
        end

        function test_bad_distribution(self)
            % doesn't sum to one
            self.verifyError(@() matspace.utils.calculate_bin(1000, [0.5 0.3]), ?MException);
        end
    end
end