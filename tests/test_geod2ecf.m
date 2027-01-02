classdef test_geod2ecf < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the geod2ecf function with the following cases:
    %     Nominal
    %     Separate inputs and outputs
    %     One point at a time
    %     Column inputs
    %     One altitude for all points
    %     Feet
    %     Round trip
    %     Empty
    %     Bad inputs

    properties
        func = @matspace.earth.geod2ecf;
        a,
        b,
        lla,
        xyz,
    end

    methods (TestMethodSetup)
        function initialize(self)
            [self.a, self.b] = matspace.earth.get_earth_shape();
            % the longitude doesn't matter at the poles
            self.lla = [0 0 0; 0 pi/4 0; pi/2 0 0; -pi/2 0 100; pi/2 pi/4 -100].';
            self.xyz = [self.a 0 0; self.a/sqrt(2) self.a/sqrt(2) 0; 0 0 self.b; 0 0 -self.b-100; 0 0 self.b-100].';
        end
    end

    methods (Test)
        function test_nominal(self)
            self.verifyEqual(self.func(self.lla), self.xyz, AbsTol=1e-8);
        end

        function test_separate(self)
            [x, y, z] = self.func(self.lla);
            self.verifyEqual([x; y; z], self.xyz, AbsTol=1e-8);
            xyz = self.func(self.lla(1, :), self.lla(2, :), self.lla(3, :));
            self.verifyEqual(xyz, self.xyz, AbsTol=1e-8);
            [x, y, z] = self.func(self.lla(1, :), self.lla(2, :), self.lla(3, :));
            self.verifyEqual([x; y; z], self.xyz, AbsTol=1e-8);
        end

        function test_single_points(self)
            for i = 1:size(self.lla, 2)
                self.verifyEqual(self.func(self.lla(:, i)), self.xyz(:, i), AbsTol=1e-8);
                xyz = self.func(self.lla(1, i), self.lla(2, i), self.lla(3, i));
                self.verifyEqual(xyz, self.xyz(:, i), AbsTol=1e-8);
            end
        end

        function test_columns(self)
            xyz = self.func(self.lla(1, :).', self.lla(2, :).', self.lla(3, :).');
            self.verifyEqual(xyz, self.xyz, AbsTol=1e-8);
        end

        function test_scalar_expansion(self)
            self.verifyEqual(self.func([0 0.5], [1 2], 100), self.func([0 0.5; 1 2; 100 100]));
            self.verifyEqual(self.func(0.5, [1 2], 100), self.func([0.5 0.5; 1 2; 100 100]));
        end

        function test_feet(self)
            lla = self.lla .* [1; 1; 1/0.3048];
            self.verifyEqual(self.func(lla, Units='ft'), self.xyz / 0.3048, AbsTol=1e-7);
            xyz = self.func(lla(1, :), lla(2, :), lla(3, :), Units="ft");
            self.verifyEqual(xyz, self.xyz / 0.3048, AbsTol=1e-7);
        end

        function test_round_trip(self)
            lats = deg2rad(-90:90);
            lons = deg2rad(linspace(-180, 180, length(lats)));
            for alt = 1000 * logspace(0, 4, 10)
                [lat, lon, alt_out] = matspace.earth.ecf2geod(self.func(lats, lons, alt));
                self.verifyEqual(self.a * lat, self.a * lats, AbsTol=1e-8);
                self.verifyEqual(self.a * lon, self.a * lons, AbsTol=1e-8);
                self.verifyEqual(alt_out, repmat(alt, size(lats)), AbsTol=1e-8);
            end
        end

        function test_empty(self)
            self.verifyEqual(self.func(zeros(3, 0)), zeros(3, 0));
        end

        function test_bad(self)
            self.verifyError(@() self.func(self.lla, Units='furlong'), 'MATLAB:validators:mustBeMember');
            self.verifyError(@() self.func([0 0 0]), 'matspace:earth:BadSize');
            self.verifyError(@() self.func(0, 0), 'matspace:earth:UnexpectedNargin');
        end
    end
end