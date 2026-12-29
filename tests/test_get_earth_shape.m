classdef test_get_earth_shape < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the get_earth_shape function with the following cases:
    %     Nominal
    %     Feet
    %     Bad units

    properties
        func = @matspace.earth.get_earth_shape;
    end

    methods (Test)
        function test_nominal(self)
            [a, b, f] = self.func();
            self.verifyEqual(a, 6378137);
            self.verifyEqual(b, 6356752.314245179, AbsTol=1e-8);
            self.verifyEqual(f, 1 - b/a, AbsTol=1e-15);
        end

        function test_feet(self)
            [a, b, f] = self.func('m');
            [a_ft, b_ft, f_ft] = self.func("ft");
            self.verifyEqual(0.3048 * [a_ft, b_ft], [a, b], RelTol=1e-15);
            self.verifyEqual(f_ft, f);
        end

        function test_bad_units(self)
            self.verifyError(@() self.func('furlong'), 'MATLAB:validators:mustBeMember');
        end
    end
end