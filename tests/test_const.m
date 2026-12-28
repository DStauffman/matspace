classdef test_const < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the const function with the following cases:
    %     Types
    %     Pairs of inverse conversions

    methods (Test)
        function test_types(self)
            for name = ["ARCSEC2RAD", "DEG2RAD", "ONE_HOUR", "ONE_MINUTE", "RAD2ARCSEC", "RAD2DEG"]
                value = matspace.const.(name)();
                self.verifyClass(value, 'double', name);
                self.verifySize(value, [1 1], name);
            end
            for name = ["DEGREE_SIGN", "MICRO_SIGN"]
                value = matspace.const.(name)();
                self.verifyEqual(strlength(value), 1, name);
            end
        end

        function test_pairs(self)
            self.verifyEqual(matspace.const.ONE_MINUTE^2, matspace.const.ONE_HOUR);
            self.verifyEqual(matspace.const.DEG2RAD * matspace.const.RAD2DEG, 1, AbsTol=1e-14);
            self.verifyEqual(matspace.const.ARCSEC2RAD * matspace.const.RAD2ARCSEC, 1, AbsTol=1e-14);
        end
    end
end