classdef test_quat_from_rotation_vector < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_from_rotation_vector function with the following cases:
    %     Rotations about each axis (x3)
    %     Single input
    %     Multiple vectors
    %     Multiple vectors with different angles
    %     Null vector (x2)
    %     Empty
    %     More than a full rotation

    properties
        angles,
        unit345,
        tolerance,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.angles    = (0:0.01:2*pi) - pi;
            self.unit345   = sqrt([9/50; 16/50; 0.5]); % unit([3; 4; 5])
            self.tolerance = 1e-14;
        end
    end

    methods (Test)
        function test_each_axis(self)
            axes = eye(3);
            for i = 1:3
                quat = matspace.quaternions.quat_from_rotation_vector(axes(:, i) * self.angles);
                exp = matspace.quaternions.qrot(i, self.angles);
                self.verifyEqual(quat, exp, AbsTol=self.tolerance);
            end
        end

        function test_single_input(self)
            import matspace.quaternions.qrot
            import matspace.quaternions.quat_mult
            quat = matspace.quaternions.quat_from_rotation_vector(1e-6 * sqrt(50) * self.unit345);
            exp = quat_mult(quat_mult(qrot(1, 3e-6), qrot(2, 4e-6)), qrot(3, 5e-6));
            self.verifyEqual(quat, exp, AbsTol=1e-10);
        end

        function test_multiple_vectors(self)
            import matspace.quaternions.qrot
            import matspace.quaternions.quat_mult
            angle = 1e-6 * sqrt(50);
            quat = matspace.quaternions.quat_from_rotation_vector(angle * [eye(3), self.unit345]);
            exp = [qrot([1 2 3], angle), quat_mult(quat_mult(qrot(1, 3e-6), qrot(2, 4e-6)), qrot(3, 5e-6))];
            self.verifyEqual(quat, exp, AbsTol=1e-10);
        end

        function test_multiple_angles(self)
            axis = [eye(3), repmat(sqrt(3)/3, 3, 1)];
            angle = [-0.5, 1.5, 5.5, 0];
            quat = matspace.quaternions.quat_from_rotation_vector(angle .* axis);
            exp = matspace.quaternions.qrot([1 2 3 1], angle);
            self.verifyEqual(quat, exp, AbsTol=self.tolerance);
        end

        function test_null_vector(self)
            quat = matspace.quaternions.quat_from_rotation_vector(zeros(3, 1));
            self.verifyEqual(quat, [0; 0; 0; 1]);
        end

        function test_null_vector_2d(self)
            rv = zeros(3, 4);
            rv(2, 2) = 0.2;
            quat = matspace.quaternions.quat_from_rotation_vector(rv);
            null = [0; 0; 0; 1];
            exp = [null, matspace.quaternions.qrot(2, 0.2), null, null];
            self.verifyEqual(quat, exp, AbsTol=self.tolerance);
        end

        function test_empty(self)
            quat = matspace.quaternions.quat_from_rotation_vector(zeros(3, 0));
            self.verifyEqual(quat, zeros(4, 0));
        end

        function test_larger_angle(self)
            % 5.1*pi is the same as -0.9*pi, which has a positive scalar
            quat = matspace.quaternions.quat_from_rotation_vector([0; 0; 5.1*pi]);
            self.verifyEqual(quat, [0; 0; -sin(0.45*pi); cos(0.45*pi)], AbsTol=self.tolerance);
        end
    end
end