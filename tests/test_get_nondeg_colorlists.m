classdef test_get_nondeg_colorlists < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the get_nondeg_colorlists function with the following cases:
    %     One
    %     Two
    %     Three
    %     Four
    %     5-10
    %     More than 10

    properties
        xkcd,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.xkcd = matspace.plotting.colors.get_xkcd_colors();
        end
    end

    methods (Test)
        function test_one(self)
            clist = matspace.plotting.colors.get_nondeg_colorlists(1);
            self.verifySize(clist, [3 3]);
            self.verifyEqual(clist(1, :), [31 119 180] / 255); % #1f77b4
            self.verifyEqual(clist(2, :), self.xkcd.blue);
            self.verifyEqual(clist(3, :), [31 119 180] / 255);
        end

        function test_two_to_four(self)
            for i = 2:4
                clist = matspace.plotting.colors.get_nondeg_colorlists(i);
                self.verifySize(clist, [3*i 3]);
                self.verifyEqual(clist(1, :), self.xkcd.red);
                self.verifyEqual(clist(i + 1, :), self.xkcd.fuchsia);
                self.verifyEqual(clist(2*i + 1, :), self.xkcd.red);
            end
        end

        function test_five_and_up(self)
            tab20 = matspace.plotting.colors.tab20();
            for i = [5 8 10 11 15 20 50]
                clist = matspace.plotting.colors.get_nondeg_colorlists(i);
                self.verifySize(clist, [3*i 3]);
                self.verifyEqual(clist(1, :), tab20(1, :));
                self.verifyEqual(clist(i + 1, :), tab20(2, :));
                self.verifyEqual(clist(2*i + 1, :), tab20(1, :));
            end
        end
    end
end