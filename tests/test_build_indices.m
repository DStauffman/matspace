classdef test_build_indices < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the build_indices function with the following cases:
    %     No times
    %     All empty
    %     First empty
    %     Last empty
    %     Different times
    %     Shared time
    %     Dates

    properties
        time,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.time = 0:4;
        end
    end

    methods (Test)
        function test_no_times(self)
            ix = matspace.plotting.private.build_indices({}, -inf, inf);
            self.verifyEmpty(ix.pts);
            self.verifyEmpty(ix.one);
        end

        function test_all_empty(self)
            ix = matspace.plotting.private.build_indices({[], []}, -inf, inf);
            self.verifyEmpty(ix.pts);
            self.verifyEqual(cellfun(@numel, ix.one), [0 0]);
        end

        function test_first_empty(self)
            ix = matspace.plotting.private.build_indices({[], self.time}, -inf, inf);
            self.verifyEqual(ix.pts, [0 4]);
            self.verifyEqual(cellfun(@numel, ix.one), [0 5]);
        end

        function test_last_empty(self)
            ix = matspace.plotting.private.build_indices({self.time, []}, -inf, inf);
            self.verifyEqual(ix.pts, [0 4]);
            self.verifyEqual(cellfun(@numel, ix.one), [5 0]);
        end

        function test_different_times(self)
            ix = matspace.plotting.private.build_indices({self.time, self.time + 2}, 1, 5);
            self.verifyEqual(ix.pts, [1 5]);
            self.verifyEqual(ix.one, {logical([0 1 1 1 1]), logical([1 1 1 1 0])});
        end

        function test_shared_time(self)
            ix = matspace.plotting.private.build_indices({self.time, self.time, self.time}, 1, 3, Label='two');
            self.verifyEqual(ix.pts, [1 3]);
            % should have exactly one set of indices per channel
            self.verifyEqual(ix.two, repmat({logical([0 1 1 1 0])}, 1, 3));
        end

        function test_dates(self)
            dates = datetime(2026, 1, 15) + seconds(self.time);
            for times = {{dates, dates}, {[], dates, dates}, {dates, dates(1:4)}}
                ix = matspace.plotting.private.build_indices(times{1}, dates(2), dates(4));
                self.verifyEqual(ix.pts, dates([2 4]));
                self.verifyEqual(cellfun(@nnz, ix.one), 3 * ~cellfun(@isempty, times{1}));
            end
        end
    end
end