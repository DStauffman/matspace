classdef test_quat_times_vector < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_times_vector function with the following cases:
    %     Nominal
    %     Array inputs
    %     One quaternion, multiple vectors
    %     Multiple quaternions, one vector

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
                vec = matspace.quaternions.quat_times_vector(self.quat(:, i), self.vec(:, i));
                self.verifyEqual(vec, self.out(:, i), AbsTol=1e-14);
            end
        end

        function test_array(self)
            vec = matspace.quaternions.quat_times_vector(self.quat, self.vec);
            self.verifyEqual(vec, self.out, AbsTol=1e-14);
        end

        function test_vector_array(self)
            quat = self.quat(:, 1);
            vec1 = matspace.quaternions.quat_times_vector(quat, self.vec);
            vec2 = matspace.quaternions.quat_times_vector([quat, quat], self.vec);
            self.verifyEqual(vec1, vec2, AbsTol=1e-14);
        end

        function test_array_vector(self)
            vec = self.vec(:, 1);
            vec1 = matspace.quaternions.quat_times_vector(self.quat, vec);
            vec2 = matspace.quaternions.quat_times_vector(self.quat, [vec, vec]);
            self.verifyEqual(vec1, vec2, AbsTol=1e-14);
        end
    end
end