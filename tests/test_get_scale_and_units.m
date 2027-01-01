classdef test_get_scale_and_units < matlab.unittest.TestCase

    % Tests the get_scale_and_units function with the following cases:
    %     All types
    %     Bad type

    properties (TestParameter)
        % type, and the expected scale and units
        type = struct(unity={{'unity', 1, ''}}, population={{'population', 1, '#'}}, ...
            percentage={{'percentage', 100, '%'}}, per_100k={{'per 100K', 100000, 'per 100,000'}}, ...
            cost={{'cost', 1e-3, '$K''s'}});
    end

    methods (Test)
        function test_types(self, type)
            [scale, units] = matspace.plotting.get_scale_and_units(type{1});
            self.verifyEqual(scale, type{2});
            self.verifyEqual(units, type{3});
        end

        function test_bad_type(self)
            self.verifyError(@() matspace.plotting.get_scale_and_units('bad'), 'matspace:plotting:BadPlotType');
        end
    end
end