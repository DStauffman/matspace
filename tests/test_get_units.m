classdef test_get_units < matlab.unittest.TestCase

    % Tests the get_units function with the following cases:
    %     Nominal
    %     Legend uses second units when empty
    %     No conversions
    %     Scale factors
    %     Labels and factors
    %     Radians
    %     Strings
    %     Bad prefix

    methods
        function check(self, units, second_units, legend_scale, exp)
            % checks all four outputs
            out = cell(1, 4);
            [out{:}] = matspace.plotting.private.get_units(units, second_units, legend_scale);
            self.verifyEqual(string(out([1 3])), string(exp([1 3])));
            self.verifyEqual(out([2 4]), exp([2 4]), RelTol=1e-12);
        end
    end

    methods (Test)
        function test_nominal(self)
            self.check('m', 'milli', 'micro', {'mm', 1e3, '\mum', 1e6});
            self.check('m', 'milli', 'unity', {'mm', 1e3, 'm', 1});
        end

        function test_empty_legend(self)
            self.check('m', 'milli', '', {'mm', 1e3, 'mm', 1e3});
            self.check('m', {'ft', 3.28}, [], {'ft', 3.28, 'ft', 3.28});
        end

        function test_no_conversions(self)
            self.check('m', '', '', {'', 1, '', 1});
            self.check('m', '', 'milli', {'', 1, 'mm', 1e3});
        end

        function test_numbers(self)
            self.check('m', 100, '', {'', 100, '', 100});
            self.check('m', nan, 'milli', {'', nan, 'mm', 1e3});
        end

        function test_cells(self)
            self.check('m', {'ft', 3.28}, {'%', 100}, {'ft', 3.28, '%', 100});
        end

        function test_radians(self)
            self.check('rad', 'arcsecond', 'milli', {'asec', matspace.const.RAD2ARCSEC, 'mrad', 1e3});
        end

        function test_strings(self)
            self.check("m", "milli", "unity", {'mm', 1e3, 'm', 1});
            self.check("m", "milli", "", {'mm', 1e3, 'mm', 1e3});
        end

        function test_bad_prefix(self)
            self.verifyError(@() matspace.plotting.private.get_units('m', 'bad', ''), 'matspace:plotting:InvalidPrefix');
            self.verifyError(@() matspace.plotting.private.get_units('m', '', 'bad'), 'matspace:plotting:InvalidPrefix');
        end
    end
end