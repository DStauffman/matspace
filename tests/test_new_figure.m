classdef test_new_figure < matlab.unittest.TestCase

    % Tests the new_figure function with the following cases:
    %     Nominal
    %     Defaults
    %     Each theme
    %     Bad theme

    properties
        fig,
    end

    methods (TestMethodTeardown)
        function close_figure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_nominal(self)
            self.fig = matspace.plotting.private.new_figure(Name='Test', Visible='off');
            self.verifyEqual(self.fig.Name, 'Test');
            self.verifyFalse(logical(self.fig.Visible));
        end

        function test_defaults(self)
            self.fig = matspace.plotting.private.new_figure();
            self.verifyEmpty(self.fig.Name);
            self.verifyTrue(logical(self.fig.Visible));
        end

        function test_themes(self)
            for theme = ["light", "dark"]
                this_fig = matspace.plotting.private.new_figure(Visible='off', Theme=theme);
                self.fig = [self.fig, this_fig];
                if ~isMATLABReleaseOlderThan('R2025a')
                    self.verifyEqual(string(this_fig.Theme.BaseColorStyle), theme);
                end
            end
        end

        function test_bad_theme(self)
            self.verifyError(@() matspace.plotting.private.new_figure(Theme='bad'), 'MATLAB:validators:mustBeMember');
        end
    end
end