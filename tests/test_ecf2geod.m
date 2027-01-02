classdef test_ecf2geod < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the ecf2geod function with the following cases:
    %     Nominal
    %     Separate inputs and outputs
    %     One point at a time
    %     Column inputs
    %     Feet
    %     Near the poles
    %     NaNs and the center of the Earth
    %     Bad inputs

    properties
        func = @matspace.earth.ecf2geod;
        lla,
        xyz,
    end

    methods (TestMethodSetup)
        function initialize(self)
            [a, b] = matspace.earth.get_earth_shape();
            self.lla = [0 0 0; 0 pi/4 0; pi/2 0 0; -pi/2 0 100].';
            self.xyz = [a 0 0; a/sqrt(2) a/sqrt(2) 0; 0 0 b; 0 0 -b-100].';
        end
    end

    methods (Test)
        function test_nominal(self)
            self.verifyEqual(self.func(self.xyz), self.lla, AbsTol=1e-8);
        end

        function test_separate(self)
            [lat, lon, alt] = self.func(self.xyz);
            self.verifyEqual([lat; lon; alt], self.lla, AbsTol=1e-8);
            lla = self.func(self.xyz(1, :), self.xyz(2, :), self.xyz(3, :));
            self.verifyEqual(lla, self.lla, AbsTol=1e-8);
            [lat, lon, alt] = self.func(self.xyz(1, :), self.xyz(2, :), self.xyz(3, :));
            self.verifyEqual([lat; lon; alt], self.lla, AbsTol=1e-8);
        end

        function test_single_points(self)
            for i = 1:size(self.xyz, 2)
                self.verifyEqual(self.func(self.xyz(:, i)), self.lla(:, i), AbsTol=1e-8);
                lla = self.func(self.xyz(1, i), self.xyz(2, i), self.xyz(3, i));
                self.verifyEqual(lla, self.lla(:, i), AbsTol=1e-8);
            end
        end

        function test_columns(self)
            lla = self.func(self.xyz(1, :).', self.xyz(2, :).', self.xyz(3, :).');
            self.verifyEqual(lla, self.lla, AbsTol=1e-8);
        end

        function test_feet(self)
            exp = self.lla .* [1; 1; 1/0.3048];
            self.verifyEqual(self.func(self.xyz / 0.3048, Units='ft'), exp, AbsTol=1e-7);
        end

        function test_near_poles(self)
            offset = [0, logspace(-10, -1, 200)];
            lat = [pi/2 - offset, offset - pi/2];
            for alt = [-1e4, 0, 4e5]
                [out_lat, out_lon, out_alt] = self.func(matspace.earth.geod2ecf(lat, 0.5, alt));
                self.verifyEqual(out_lat, lat, AbsTol=1e-14);
                self.verifyEqual(out_lon(offset > 0), repmat(0.5, 1, nnz(offset > 0)), AbsTol=1e-14);
                self.verifyEqual(out_alt, repmat(alt, size(lat)), AbsTol=1e-7);
            end
        end

        function test_nans(self)
            lla = self.func([self.xyz(:, 2), nan(3, 1), self.xyz(:, 4)]);
            self.verifyEqual(lla, [self.lla(:, 2), nan(3, 1), self.lla(:, 4)], AbsTol=1e-8);
            [lat, ~, alt] = self.func([0; 0; 0]);
            self.verifyEqual([lat alt], [nan nan]);
        end

        function test_bad(self)
            self.verifyError(@() self.func(self.xyz, Units='furlong'), 'MATLAB:validators:mustBeMember');
            self.verifyError(@() self.func([7e6 0 0]), 'matspace:earth:BadSize');
            self.verifyError(@() self.func([7e6 7e6], [0 0], 0), 'matspace:earth:BadSize');
            self.verifyError(@() self.func(7e6, 0), 'matspace:earth:UnexpectedNargin');
        end
    end
end