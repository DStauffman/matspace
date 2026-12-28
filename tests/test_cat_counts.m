classdef test_cat_counts < matlab.unittest.TestCase

    % Tests the cat_counts function with the following cases:
    %     Nominal
    %     Values not in a category
    %     Unordered categories
    %     No data

    methods (Test)
        function test_nominal(self)
            n = matspace.coder.cat_counts([1 2 3 1 1 4 3], [1 2 3 4]);
            self.verifyEqual(n, [3; 1; 2; 1]);
        end

        function test_unmatched(self)
            n = matspace.coder.cat_counts([1; 2; 8; nan; 1.5], [1 2 9]);
            self.verifyEqual(n, [1; 1; 0]);
        end

        function test_unordered(self)
            n = matspace.coder.cat_counts([1 2 2 -5 -5 -5], [2 -5 1]);
            self.verifyEqual(n, [2; 3; 1]);
        end

        function test_no_data(self)
            self.verifyEqual(matspace.coder.cat_counts([], [1 2]), [0; 0]);
            self.verifyEqual(matspace.coder.cat_counts([1 2], []), zeros(0, 1));
        end
    end
end