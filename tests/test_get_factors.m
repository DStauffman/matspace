classdef test_get_factors < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the get_factors function with the following cases:
    %     Nominal
    %     Inverses
    %     Bad prefix
    %     Bad numbers
    %     English units
    %     Percentage

    properties
        prefix,
        mult,
        label,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.prefix = {'yotta', 'zetta', 'exa', 'peta', 'tera', 'giga', 'mega', 'kilo', 'hecto', 'deca', 'unity', ...
                'deci', 'centi', 'milli', 'micro', 'nano', 'pico', 'femto', 'atto', 'zepto', 'yocto'};
            self.mult   = [1e24 1e21 1e18 1e15 1e12 1e9 1e6 1e3 1e2 1e1 1 1e-1 1e-2 1e-3 1e-6 1e-9 1e-12 1e-15 1e-18 1e-21 1e-24];
            self.label  = {'Y', 'Z', 'E', 'P', 'T', 'G', 'M', 'k', 'h', 'da', '', 'd', 'c', 'm', '\mu', 'n', 'p', 'f', 'a', 'z', 'y'};
        end
    end

    methods (Test)
        function test_nominal(self)
            for i = 1:length(self.prefix)
                [mult, label] = matspace.plotting.get_factors(self.prefix{i});
                self.verifyEqual(mult, self.mult(i), self.prefix{i});
                self.verifyEqual(string(label), string(self.label{i}), self.prefix{i});
            end
        end

        function test_inverses(self)
            for i = 1:length(self.prefix)
                [mult, label] = matspace.plotting.get_factors(self.prefix{i}, true);
                self.verifyEqual(mult, 1/self.mult(i), self.prefix{i}, RelTol=1e-14);
                self.verifyEqual(string(label), string(self.label{i}), self.prefix{i});
            end
        end

        function test_bad_prefix(self)
            self.verifyError(@() matspace.plotting.get_factors('bad_prefix_name'), 'matspace:plotting:InvalidPrefix');
        end

        function test_bad_numbers(self)
            % Note: this is an outdated API, so it should error
            self.verifyError(@() matspace.plotting.get_factors(10), 'matspace:plotting:InvalidPrefix');
            self.verifyError(@() matspace.plotting.get_factors(0.3), 'matspace:plotting:InvalidPrefix');
        end

        function test_english_units(self)
            deg2rad = matspace.const.DEG2RAD;
            names  = {'arcminute', 'arcsecond', 'milliarcsecond', 'microarcsecond', 'arcsecond^2'};
            mults  = [deg2rad/60, deg2rad/3600, deg2rad/3600/1e3, deg2rad/3600/1e6, deg2rad^2/3600^2];
            labels = {'amin', 'asec', 'mas', [matspace.const.MICRO_SIGN, 'as'], 'asec^2'};
            for i = 1:length(names)
                [mult, label] = matspace.plotting.get_factors(names{i});
                self.verifyEqual(mult, mults(i), names{i}, RelTol=1e-14);
                self.verifyEqual(label, labels{i}, names{i});
                [mult, label] = matspace.plotting.get_factors(names{i}, true);
                self.verifyEqual(mult, 1/mults(i), names{i}, RelTol=1e-14);
                self.verifyEqual(label, labels{i}, names{i});
            end
        end

        function test_percentage(self)
            [mult, label] = matspace.plotting.get_factors('percentage');
            self.verifyEqual(mult, 0.01);
            self.verifyEqual(label, '%');
            [mult, label] = matspace.plotting.get_factors('percentage', true);
            self.verifyEqual(mult, 100);
            self.verifyEqual(label, '%');
        end
    end
end