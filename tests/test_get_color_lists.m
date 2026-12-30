classdef test_get_color_lists < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the get_color_lists function with the following cases:
    %     Expected lists
    %     Valid colors
    %     Combined lists

    properties
        color_lists,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.color_lists = matspace.plotting.colors.get_color_lists();
        end
    end

    methods (Test)
        function test_expected_lists(self)
            sizes = struct(same=1, same_old=1, single=1, sing_off=1, double=2, dbl_off=2, vec=3, vec_off=3, ...
                quat=4, quat_off=4, sing_diff=2, sing_diff_r=2, sing_comp=3, sing_comp_r=3, dbl_diff=4, ...
                dbl_diff_r=4, dbl_comp=6, dbl_comp_r=6, vec_diff=6, vec_diff_r=6, vec_comp=9, vec_comp_r=9, ...
                quat_diff=8, quat_diff_r=8, quat_comp=12, quat_comp_r=12, default=7, previous=7);
            self.verifyEqual(sort(fieldnames(self.color_lists)), sort(fieldnames(sizes)));
            for name = string(fieldnames(sizes))'
                self.verifySize(self.color_lists.(name), [sizes.(name) 3], name);
            end
        end

        function test_valid_colors(self)
            for name = string(fieldnames(self.color_lists))'
                colors = self.color_lists.(name);
                self.verifyTrue(all(colors >= 0 & colors <= 1, 'all'), name);
            end
        end

        function test_combined_lists(self)
            xkcd = matspace.plotting.colors.get_xkcd_colors(fullfile(matspace.paths.get_root_dir(), 'data', ...
                'xkcd_rgb_colors.txt'));
            self.verifyEqual(self.color_lists.quat_diff(1, :), xkcd.fuchsia);
            self.verifyEqual(self.color_lists.quat_diff(8, :), xkcd.chocolate);
            % the reversed lists start with the main colors instead of the alternate ones
            self.verifyEqual(self.color_lists.quat_diff_r, self.color_lists.quat_diff([5:8, 1:4], :));
            self.verifyEqual(self.color_lists.vec_diff_r, self.color_lists.vec_diff([4:6, 1:3], :));
            self.verifyEqual(self.color_lists.dbl_diff_r, self.color_lists.dbl_diff([3:4, 1:2], :));
            self.verifyEqual(self.color_lists.sing_diff_r, self.color_lists.sing_diff([2 1], :));
        end
    end
end