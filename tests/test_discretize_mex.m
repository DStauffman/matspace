classdef test_discretize_mex < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the discretize_mex function with the following cases:
    %     Nominal
    %     Bad minimum
    %     Bad maximum
    %     Bad both
    %     Empty input
    %     NaNs
    %     Scalar

    properties
        edges,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.edges = [-1 2 3.1 4 4.4 6 20];
        end
    end

    methods (Test)
        function test_nominal(self)
            out = matspace.coder.discretize_mex([1.1 2.2 3.3 3.3 5.5 10], self.edges);
            self.verifyEqual(out, [1; 2; 3; 3; 5; 6]);
        end

        function test_bad_min(self)
            self.verifyError(@() matspace.coder.discretize_mex([-5 5], self.edges, true), 'matspace:coder:BadDiscretization');
            self.verifyEqual(matspace.coder.discretize_mex([-5 5], self.edges), [nan; 5]);
        end

        function test_bad_max(self)
            self.verifyError(@() matspace.coder.discretize_mex([5 25], self.edges, true), 'matspace:coder:BadDiscretization');
            self.verifyEqual(matspace.coder.discretize_mex([5 25], self.edges), [5; nan]);
        end

        function test_bad_both(self)
            self.verifyError(@() matspace.coder.discretize_mex([25 -5 5], self.edges, true), 'matspace:coder:BadDiscretization');
        end

        function test_empty(self)
            self.verifyEmpty(matspace.coder.discretize_mex([], self.edges));
        end

        function test_nans(self)
            self.verifyError(@() matspace.coder.discretize_mex([1 10 nan], self.edges, true), 'matspace:coder:BadDiscretization');
        end

        function test_scalar(self)
            self.verifyError(@() matspace.coder.discretize_mex(-0.5, [0 1], true), 'matspace:coder:BadDiscretization');
        end
    end
end