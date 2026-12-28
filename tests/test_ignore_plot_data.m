classdef test_ignore_plot_data < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the ignore_plot_data function with the following cases:
    %     Empty data
    %     Not ignoring
    %     Ignoring full data
    %     Ignoring specific columns

    properties
        data,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.data = zeros(3, 10);
        end
    end

    methods (Test)
        function test_empty(self)
            self.verifyTrue(matspace.plotting.ignore_plot_data([], true));
            self.verifyTrue(matspace.plotting.ignore_plot_data([], true, 1));
        end

        function test_empty_not_ignoring(self)
            self.assumeTrue(matspace.plotting.ignore_plot_data([], false), ...
                'Known difference from Python, which always ignores missing data.');
        end

        function test_not_ignoring(self)
            self.verifyFalse(matspace.plotting.ignore_plot_data(self.data, false));
            self.verifyFalse(matspace.plotting.ignore_plot_data(self.data, false, 1));
        end

        function test_ignoring_no_col(self)
            self.verifyTrue(matspace.plotting.ignore_plot_data(self.data, true));
            self.data(2, 3) = nan;
            self.verifyTrue(matspace.plotting.ignore_plot_data(self.data, true));
            self.data(3, 6) = 0.1;
            self.verifyFalse(matspace.plotting.ignore_plot_data(self.data, true));
        end

        function test_ignoring_col(self)
            self.verifyTrue(matspace.plotting.ignore_plot_data(self.data, true, 2));
            self.data(2, 3) = nan;
            self.verifyTrue(matspace.plotting.ignore_plot_data(self.data, true, 1));
            self.verifyTrue(matspace.plotting.ignore_plot_data(self.data, true, 3));
            self.data(3, 6) = 0.1;
            self.verifyTrue(matspace.plotting.ignore_plot_data(self.data, true, 1));
            self.verifyTrue(matspace.plotting.ignore_plot_data(self.data, true, 2));
            self.verifyFalse(matspace.plotting.ignore_plot_data(self.data, true, 6));
        end
    end
end