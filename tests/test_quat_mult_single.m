classdef test_quat_mult_single < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_mult_single function with the following cases:
    %     Nominal (x2 different quats)
    %     Negative scalar component
    %     Reverse order

    properties
        q1,
        q2,
        q3,
        q4,
        q5,
        q6,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.q1 = matspace.quaternions.qrot(1, pi/2);
            self.q2 = matspace.quaternions.qrot(2, -pi);
            self.q3 = matspace.quaternions.qrot(3, pi/3);
            self.q4 = [0; -sqrt(2)/2; sqrt(2)/2; 0]; % q1*q2
            self.q5 = [0.5; -sqrt(3)/2; 0; 0]; % q2*q3
            self.q6 = [0.5; 0.5; 0.5; 0.5]; % q6*q6 = inv(q6), and triggers negative scalar component
        end
    end

    methods (Test)
        function test_nominal(self)
            import matspace.quaternions.quat_mult_single
            self.verifyEqual(quat_mult_single(self.q1, self.q2), self.q4, AbsTol=1e-14);
            self.verifyEqual(quat_mult_single(self.q2, self.q3), self.q5, AbsTol=1e-14);
        end

        function test_negative_scalar(self)
            quat = matspace.quaternions.quat_mult_single(self.q6, self.q6);
            self.verifyEqual(quat, matspace.quaternions.quat_inv(self.q6), AbsTol=1e-14);
        end

        function test_reverse(self)
            import matspace.quaternions.quat_inv
            import matspace.quaternions.quat_mult_single
            quat1 = quat_mult_single(self.q2, self.q1);
            quat2 = quat_inv(quat_mult_single(quat_inv(self.q1), quat_inv(self.q2)));
            self.verifyEqual(quat1, quat2, AbsTol=1e-14);
        end
    end
end