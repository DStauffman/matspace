classdef test_icer < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the icer function with the following cases:
    %     nominal
    %     no domination
    %     reverse order
    %     single scalar input
    %     row vectors
    %     bad values (should error)
    %     bad sizes (should error)
    %     given and default names

    properties
        cost,
        qaly,
        inc_cost,
        inc_qaly,
        icer_out,
        order
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.cost     = [250e3; 750e3; 2.25e6; 3.75e6];
            self.qaly     = [20; 30; 40; 80];
            self.inc_cost = [250e3; 500e3; 3e6];
            self.inc_qaly = [20; 10; 50];
            self.icer_out = [12500; 50000; 60000];
            self.order    = [1; 2; nan; 3];
        end
    end

    methods (Test)
        function test_slide_example(self)
            [inc_cost, inc_qaly, icer_out, order] = matspace.stats.icer(self.cost, self.qaly);
            self.verifyEqual(inc_cost, self.inc_cost, 'Incremental cost mismatch.');
            self.verifyEqual(inc_qaly, self.inc_qaly, 'Incremental QALY mismatch.');
            self.verifyEqual(icer_out, self.icer_out, 'ICER mismatch.');
            self.verifyEqual(order, self.order, 'Order mismatch.');
        end

        function test_no_domination(self)
            ix = [1 2 4];
            [inc_cost, inc_qaly, icer_out, order] = matspace.stats.icer(self.cost(ix), self.qaly(ix));
            self.verifyEqual(inc_cost, self.inc_cost, 'Incremental cost mismatch.');
            self.verifyEqual(inc_qaly, self.inc_qaly, 'Incremental QALY mismatch.');
            self.verifyEqual(icer_out, self.icer_out, 'ICER mismatch.');
            self.verifyEqual(order, self.order(ix), 'Order mismatch.');
        end

        function test_reverse_order(self)
            ix = [4 3 2 1];
            [inc_cost, inc_qaly, icer_out, order] = matspace.stats.icer(self.cost(ix), self.qaly(ix));
            self.verifyEqual(inc_cost, self.inc_cost, 'Incremental cost mismatch.');
            self.verifyEqual(inc_qaly, self.inc_qaly, 'Incremental QALY mismatch.');
            self.verifyEqual(icer_out, self.icer_out, 'ICER mismatch.');
            self.verifyEqual(order, self.order(ix), 'Order mismatch.');
        end

        function test_single_input(self)
            ix = 1;
            [inc_cost, inc_qaly, icer_out, order] = matspace.stats.icer(self.cost(ix), self.qaly(ix));
            self.verifyEqual(inc_cost, self.inc_cost(ix), 'Incremental cost mismatch.');
            self.verifyEqual(inc_qaly, self.inc_qaly(ix), 'Incremental QALY mismatch.');
            self.verifyEqual(icer_out, self.icer_out(ix), 'ICER mismatch.');
            self.verifyEqual(order, self.order(ix), 'Order mismatch.');
        end

        function test_row_vectors(self)
            [inc_cost, inc_qaly, icer_out, order] = matspace.stats.icer(self.cost(:)', self.qaly(:)');
            self.verifyEqual(inc_cost, self.inc_cost, 'Incremental cost mismatch.');
            self.verifyEqual(inc_qaly, self.inc_qaly, 'Incremental QALY mismatch.');
            self.verifyEqual(icer_out, self.icer_out, 'ICER mismatch.');
            self.verifyEqual(order, self.order, 'Order mismatch.');
        end

        function test_bad_values(self)
            self.verifyError(@() matspace.stats.icer([1 -2 3], [4 5 6]), 'matspace:stats:BadValue');
            self.verifyError(@() matspace.stats.icer([1 2 3], [4 -5 6]), 'matspace:stats:BadValue');
        end

        function test_bad_input_sizes(self)
            self.verifyError(@() matspace.stats.icer([], []), 'matspace:stats:NoData');
            self.verifyError(@() matspace.stats.icer([1 2 3], [4 5]), 'matspace:stats:SizeMismatch');
        end

        function test_all_dominated_by_last(self)
            cost = [10; 20; 30; 1];
            qaly = [1; 2; 3; 100];
            [inc_cost, inc_qaly, icer_out, order] = matspace.stats.icer(cost, qaly);
            self.verifyEqual(inc_cost, 1, 'Incremental cost mismatch.');
            self.verifyEqual(inc_qaly, 100, 'Incremental QALY mismatch.');
            self.verifyEqual(icer_out, 0.01, 'ICER mismatch.');
            self.verifyEqual(order, [nan; nan; nan; 1], 'Order mismatch.');
        end

        function test_names(self)
            [~, ~, ~, ~, data] = matspace.stats.icer(self.cost, self.qaly, {'A', 'B', 'C', 'D'});
            self.verifyEqual(data.Strategy, {'A'; 'B'; 'C'; 'D'});
            self.verifyEqual(data.Order, self.order);
            % an empty set of names uses the default ones
            [inc_cost, ~, ~, ~, data] = matspace.stats.icer(self.cost, self.qaly, [], 1);
            self.verifyEqual(data.Strategy, "Strategy " + string((1:4)'));
            self.verifyEqual(inc_cost, [0; 500e3; 3e6]);
        end
    end
end