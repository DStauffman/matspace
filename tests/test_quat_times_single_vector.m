classdef test_quat_times_single_vector < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_times_single_vector function with the following cases:
    %     Nominal
    %     Multiple quaternions

    properties
        quat,
        vec,
        out,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.quat = [0 1; 1 0; 0 0; 0 0];
            self.vec  = [1 2; 0 0; 0 0];
            self.out  = [-1 2; 0 0; 0 0];
        end
    end

    methods (Test)
        function test_nominal(self)
            for i = 1:2
                vec = matspace.quaternions.quat_times_single_vector(self.quat(:, i), self.vec(:, i));
                self.verifyEqual(vec, self.out(:, i), AbsTol=1e-14);
            end
        end

        function test_array_vector(self)
            vec = matspace.quaternions.quat_times_single_vector(self.quat, self.vec(:, 1));
            exp = matspace.quaternions.quat_times_vector(self.quat, self.vec(:, 1));
            self.verifyEqual(vec, exp, AbsTol=1e-14);
        end
    end
end