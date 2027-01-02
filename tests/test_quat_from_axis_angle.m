classdef test_quat_from_axis_angle < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_from_axis_angle function with the following cases:
    %     Single axis, multiple angles (x3)
    %     Single inputs
    %     Multiple axes, single angle
    %     Multiple axes, multiple angles
    %     Null axis (x2)
    %     Empty angle
    %     Size mismatch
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
        function test_single_axis(self)
            axes = eye(3);
            for i = 1:3
                quat = matspace.quaternions.quat_from_axis_angle(axes(:, i), self.angles);
                exp = matspace.quaternions.qrot(i, self.angles);
                self.verifyEqual(quat, exp, AbsTol=self.tolerance);
            end
        end

        function test_single_inputs(self)
            import matspace.quaternions.qrot
            import matspace.quaternions.quat_mult
            quat = matspace.quaternions.quat_from_axis_angle(self.unit345, 1e-6 * sqrt(50));
            exp = quat_mult(quat_mult(qrot(1, 3e-6), qrot(2, 4e-6)), qrot(3, 5e-6));
            self.verifyEqual(quat, exp, AbsTol=1e-10);
        end

        function test_axes_single_angle(self)
            import matspace.quaternions.qrot
            import matspace.quaternions.quat_mult
            angle = 1e-6 * sqrt(50);
            quat = matspace.quaternions.quat_from_axis_angle([eye(3), self.unit345], angle);
            exp = [qrot([1 2 3], angle), quat_mult(quat_mult(qrot(1, 3e-6), qrot(2, 4e-6)), qrot(3, 5e-6))];
            self.verifyEqual(quat, exp, AbsTol=1e-10);
        end

        function test_multi_axis_angle(self)
            axis = [eye(3), repmat(sqrt(3)/3, 3, 1)];
            angle = [-0.5, 1.5, 5.5, 0];
            quat = matspace.quaternions.quat_from_axis_angle(axis, angle);
            exp = matspace.quaternions.qrot([1 2 3 1], angle);
            self.verifyEqual(quat, exp, AbsTol=self.tolerance);
        end

        function test_null_axis(self)
            quat = matspace.quaternions.quat_from_axis_angle(zeros(3, 1), 0.1);
            self.verifyEqual(quat, [0; 0; 0; 1]);
        end

        function test_null_axis_2d(self)
            axis = zeros(3, 4);
            axis(2, 2) = 1;
            quat = matspace.quaternions.quat_from_axis_angle(axis, [0.1, 0.2, 5.3, 0.4]);
            null = [0; 0; 0; 1];
            exp = [null, matspace.quaternions.qrot(2, 0.2), null, null];
            self.verifyEqual(quat, exp, AbsTol=self.tolerance);
        end

        function test_empty_angle(self)
            quat = matspace.quaternions.quat_from_axis_angle([1; 0; 0], []);
            self.verifyEqual(quat, zeros(4, 0));
        end

        function test_size_mismatch(self)
            self.verifyError(@() matspace.quaternions.quat_from_axis_angle(eye(3), [0.1, 0.2]), ...
                'matspace:quaternions:SizeMismatch');
        end

        function test_larger_angle(self)
            % 5.1*pi is the same as -0.9*pi, which has a positive scalar
            quat = matspace.quaternions.quat_from_axis_angle([0; 1; 0], 5.1*pi);
            self.verifyEqual(quat, [0; -sin(0.45*pi); 0; cos(0.45*pi)], AbsTol=self.tolerance);
        end
    end
end