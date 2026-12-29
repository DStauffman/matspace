classdef test_find_earth_intersect < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the find_earth_intersect function with the following cases:
    %     Nominal
    %     Backside
    %     Feet
    %     Multiple points
    %     Misses the Earth
    %     Pointing away
    %     Mix of hits and misses
    %     No direction
    %     On the surface
    %     Inside the Earth
    %     Bad units

    properties
        func = @matspace.earth.find_earth_intersect;
        position = [1e7; 1e7; 1e7];
        pointing = [-0.7274; -0.3637; -0.5819];
        exp = [1125440.234789282; 5562720.117394641; 2900596.1955236234];
        exp_back = [-5465847.317492539; 2267076.3412537305; -2372252.6176091656];
    end

    methods (Test)
        function test_nominal(self)
            earth_vec = self.func(self.position, self.pointing);
            self.verifyEqual(earth_vec, self.exp, AbsTol=1e-6);
            % check that it is on the ellipsoid
            [a, b] = matspace.earth.get_earth_shape();
            self.verifyEqual(sum((earth_vec ./ [a; a; b]).^2), 1, AbsTol=1e-14);
        end

        function test_backside(self)
            earth_vec = self.func(self.position, self.pointing, UseBackside=true);
            self.verifyEqual(earth_vec, self.exp_back, AbsTol=1e-6);
        end

        function test_feet(self)
            earth_vec = self.func(self.position / 0.3048, self.pointing, Units='ft');
            self.verifyEqual(earth_vec, self.exp / 0.3048, AbsTol=1e-6);
        end

        function test_multiple(self)
            exp = [self.exp, self.exp];
            positions = [self.position, self.position];
            pointings = [self.pointing, self.pointing];
            self.verifyEqual(self.func(positions, pointings), exp, AbsTol=1e-6);
            self.verifyEqual(self.func(self.position, pointings), exp, AbsTol=1e-6);
            self.verifyEqual(self.func(positions, self.pointing), exp, AbsTol=1e-6);
        end

        function test_misses(self)
            for use_backside = [false true]
                earth_vec = self.func(self.position, [1; -1; 0] / sqrt(2), UseBackside=use_backside);
                self.verifyEqual(earth_vec, nan(3, 1));
            end
        end

        function test_pointing_away(self)
            for use_backside = [false true]
                earth_vec = self.func(self.position, -self.pointing, UseBackside=use_backside);
                self.verifyEqual(earth_vec, nan(3, 1));
                earth_vec = self.func(self.position / 0.3048, -self.pointing, Units='ft', UseBackside=use_backside);
                self.verifyEqual(earth_vec, nan(3, 1));
            end
        end

        function test_mixed(self)
            earth_vec = self.func(self.position, [self.pointing, -self.pointing]);
            self.verifyEqual(earth_vec, [self.exp, nan(3, 1)], AbsTol=1e-6);
        end

        function test_no_direction(self)
            self.verifyEqual(self.func(self.position, zeros(3, 1)), nan(3, 1));
        end

        function test_on_surface(self)
            lat = linspace(-1.5, 1.5, 61);
            lon = linspace(-3, 3, 61);
            up  = [cos(lat).*cos(lon); cos(lat).*sin(lon); sin(lat)];
            position = matspace.earth.geod2ecf(lat, lon, 0);
            % looking down hits at the current position, while looking up doesn't hit anything
            self.verifyEqual(self.func(position, -up), position, AbsTol=1e-3);
            self.verifyEqual(self.func(position, up), nan(3, 61));
        end

        function test_inside(self)
            self.verifyEqual(self.func([1e6; 0; 0], [1; 0; 0]), nan(3, 1));
            earth_vec = self.func([1e6; 0; 0], [1; 0; 0], UseBackside=true);
            self.verifyEqual(earth_vec, [6378137; 0; 0], AbsTol=1e-6);
        end

        function test_bad_units(self)
            self.verifyError(@() self.func(self.position, self.pointing, Units='bad'), 'MATLAB:validators:mustBeMember');
        end
    end
end