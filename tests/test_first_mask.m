classdef test_first_mask < matlab.unittest.TestCase

    % Tests the first_mask function with the following cases:
    %     Nominal
    %     Gaps between true values
    %     All combinations
    %     Single column

    methods (Test)
        function test_nominal(self)
            bool_array = [0 0 0; 1 0 0; 0 1 0; 0 0 1; 1 1 0; 1 0 1; 0 1 1; 1 1 1];
            mask = matspace.utils.first_mask(bool_array);
            self.verifyEqual(mask, logical([0 0 0; 1 0 0; 0 1 0; 0 0 1; 1 0 0; 1 0 0; 0 1 0; 1 0 0]));
        end

        function test_gaps(self)
            mask = matspace.utils.first_mask([1 0 0 1; 0 1 0 1]);
            self.verifyEqual(mask, logical([1 0 0 0; 0 1 0 0]));
        end

        function test_all_combinations(self)
            bool_array = dec2bin(0:63) == '1';
            mask = matspace.utils.first_mask(bool_array);
            for i = 1:size(bool_array, 1)
                exp = false(1, 6);
                exp(find(bool_array(i, :), 1, 'first')) = true;
                self.verifyEqual(mask(i, :), exp);
            end
        end

        function test_single_column(self)
            self.verifyEqual(matspace.utils.first_mask([true; false]), [true; false]);
        end
    end
end