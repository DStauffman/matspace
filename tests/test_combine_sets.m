classdef test_combine_sets < matlab.unittest.TestCase

    % Tests the combine_sets function with the following cases:
    %     Nominal
    %     Compared to the combined data
    %     Empty sets
    %     Single points
    %     Identical values
    %     Bad sizes

    methods
        function compare(self, x, y)
            % compares the results to using all the data at once
            [n, u, s] = matspace.stats.combine_sets(length(x), mean(x), std(x), length(y), mean(y), std(y));
            self.verifyEqual(n, length(x) + length(y));
            self.verifyEqual(u, mean([x y]), AbsTol=1e-14);
            self.verifyEqual(s, std([x y]), AbsTol=1e-14);
        end
    end

    methods (Test)
        function test_nominal(self)
            [n, u, s] = matspace.stats.combine_sets(5, 1, 0.5, 10, 2, 0.25);
            self.verifyEqual(n, 15);
            self.verifyEqual(u, 5/3, AbsTol=1e-14);
            self.verifyEqual(s, sqrt((4*0.25 + 9*0.0625 + 50/15) / 14), AbsTol=1e-14);
        end

        function test_data(self)
            x = [1 4 2 8 5 7];
            y = [-3 10 0.5];
            self.compare(x, y);
            self.compare(y, x);
        end

        function test_single_points(self)
            self.compare(3, 5);
            self.compare(3, [1 2 6]);
            self.compare([1 2 6], 3);
        end

        function test_empty(self)
            % the mean and standard deviation of the empty set should not matter
            for value = [0 1 nan]
                [n, u, s] = matspace.stats.combine_sets(0, value, value, 5, 2, 0.5);
                self.verifyEqual([n u s], [5 2 0.5]);
                [n, u, s] = matspace.stats.combine_sets(5, 2, 0.5, 0, value, value);
                self.verifyEqual([n u s], [5 2 0.5]);
                [n, u, s] = matspace.stats.combine_sets(1, 2, 0, 0, value, value);
                self.verifyEqual([n u s], [1 2 0]);
                [n, u, s] = matspace.stats.combine_sets(0, value, value, 0, value, value);
                self.verifyEqual([n u s], [0 0 0]);
            end
        end

        function test_identical_values(self)
            % round-off must not lead to the square root of a negative number
            for value = 0.1:0.1:20
                [n, u, s] = matspace.stats.combine_sets(3, value, 0, 7, value, 0);
                self.verifyEqual([n u s], [10 value 0], AbsTol=1e-13);
            end
        end

        function test_bad_sizes(self)
            self.verifyError(@() matspace.stats.combine_sets(0.5, 1, 0, 0.5, 1, 0), 'matspace:stats:BadSetSize');
        end
    end
end