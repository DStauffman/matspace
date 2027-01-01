classdef test_get_unit_conversion < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the get_unit_conversion function with the following cases:
    %     Radians
    %     Arcseconds
    %     Meters
    %     Scale factor (unitless)
    %     rad^2
    %     arcsecond^2
    %     Numbers
    %     Empty
    %     Cells
    %     Percentage
    %     Bad unitless prefix (error)

    methods
        function check(self, conversion, units, exp_units, exp_mult)
            [new_units, mult] = matspace.plotting.get_unit_conversion(conversion, units);
            self.verifyEqual(string(new_units), string(exp_units));
            self.verifyEqual(mult, exp_mult, RelTol=1e-14);
        end
    end

    methods (Test)
        function test_rads(self)
            self.check('milli', 'rad', 'mrad', 1e3);
            self.check('micro', 'rad', '\murad', 1e6);
            self.check('nano', 'rad', 'nrad', 1e9);
        end

        function test_arcseconds(self)
            rad2asec = matspace.const.RAD2ARCSEC;
            self.check('arcsecond', 'rad', 'asec', rad2asec);
            self.check('milliarcsecond', 'rad', 'mas', 1e3 * rad2asec);
            self.check('microarcsecond', 'rad', [matspace.const.MICRO_SIGN, 'as'], 1e6 * rad2asec);
        end

        function test_meters(self)
            self.check('milli', 'm', 'mm', 1e3);
            self.check('micro', 'm', '\mum', 1e6);
            self.check('nano', 'm', 'nm', 1e9);
        end

        function test_unitless(self)
            for units = {'', 'unitless'}
                self.check('milli', units{1}, 'ppk', 1e3);
                self.check('micro', units{1}, 'ppm', 1e6);
                self.check('nano', units{1}, 'ppb', 1e9);
                self.check('pico', units{1}, 'ppt', 1e12);
            end
        end

        function test_rads_squared(self)
            self.check('milli', 'rad^2', '(mrad)^2', 1e6);
            self.check('micro', 'rad^2', '(\murad)^2', 1e12);
            self.check('nano', 'rad^2', '(nrad)^2', 1e18);
        end

        function test_arcseconds_squared(self)
            self.check('arcsecond^2', 'rad^2', 'asec^2', matspace.const.RAD2ARCSEC^2);
        end

        function test_numbers(self)
            self.check(10, '', '', 10);
            self.check(0.3, '', '', 0.3);
        end

        function test_empty(self)
            self.check([], '', '', 1);
        end

        function test_cells(self)
            self.check({'nrad', 1e9}, '', 'nrad', 1e9);
        end

        function test_percentage(self)
            self.check('percentage', '', '%', 100);
        end

        function test_strings(self)
            self.check("milli", "m", 'mm', 1e3);
            self.check("percentage", "", '%', 100);
            self.check("", "m", '', 1);
        end

        function test_bad_unitless(self)
            self.verifyError(@() matspace.plotting.get_unit_conversion('giga', ''), 'matspace:plotting:BadUnitConversion');
        end
    end
end