classdef test_find_earth_intersect_wrapper < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the find_earth_intersect_wrapper function with the following cases:
    %     Nominal
    %     Backside
    %     Feet
    %     Separate outputs
    %     Multiple points
    %     Frame rotations
    %     Pointing away
    %     Mix of hits and misses

    properties
        func = @matspace.earth.find_earth_intersect_wrapper;
        position_eci = [1e7; 1e7; 1e7];
        q_body_eci = [0; 0; 0; 1];
        vec_body = [-0.7274; -0.3637; -0.5819];
        q_eci2ecf = [0; 0; 0; 1];
        exp = [0.4751993756572199; 1.3711726022232205; 0];
        exp_back = [-0.3836052181937012; 2.748417646936549; 0];
    end

    methods (Test)
        function test_nominal(self)
            lla = self.func(self.position_eci, self.q_body_eci, self.vec_body, self.q_eci2ecf);
            self.verifyEqual(lla, self.exp, AbsTol=1e-7);
        end

        function test_backside(self)
            lla = self.func(self.position_eci, self.q_body_eci, self.vec_body, self.q_eci2ecf, UseBackside=true);
            self.verifyEqual(lla, self.exp_back, AbsTol=1e-7);
        end

        function test_feet(self)
            lla = self.func(self.position_eci / 0.3048, self.q_body_eci, self.vec_body, self.q_eci2ecf, Units='ft');
            self.verifyEqual(lla, self.exp, AbsTol=1e-7);
        end

        function test_separate(self)
            [lat, lon, alt] = self.func(self.position_eci, self.q_body_eci, self.vec_body, self.q_eci2ecf);
            self.verifyEqual([lat; lon; alt], self.exp, AbsTol=1e-7);
        end

        function test_multiple(self)
            pos = [self.position_eci, -self.position_eci];
            vec = [self.vec_body, -self.vec_body];
            lla = self.func(pos, self.q_body_eci, vec, self.q_eci2ecf);
            self.verifyEqual(lla, [self.exp, self.exp .* [-1; 1; 1] - [0; pi; 0]], AbsTol=1e-7);
        end

        function test_rotations(self)
            q_body_eci = matspace.quaternions.qrot(1, 0.2);
            q_eci2ecf = matspace.quaternions.qrot(3, 0.7);
            lla = self.func(self.position_eci, q_body_eci, self.vec_body, q_eci2ecf);
            % expected values are from the Python version
            self.verifyEqual(lla, [0.7264603890545427; 0.5401775713355682; 0], AbsTol=1e-7);
            % rotating about the pole only changes the longitude
            lla2 = self.func(self.position_eci, q_body_eci, self.vec_body, self.q_eci2ecf);
            self.verifyEqual(lla2 - lla, [0; 0.7; 0], AbsTol=1e-7);
        end

        function test_pointing_away(self)
            lla = self.func(self.position_eci, self.q_body_eci, -self.vec_body, self.q_eci2ecf);
            self.verifyEqual(lla, nan(3, 1));
        end

        function test_mixed(self)
            % the second position has the Earth behind it
            pos = [self.position_eci, -self.position_eci];
            lla = self.func(pos, self.q_body_eci, self.vec_body, self.q_eci2ecf);
            self.verifyEqual(lla, [self.exp, nan(3, 1)], AbsTol=1e-7);
        end
    end
end