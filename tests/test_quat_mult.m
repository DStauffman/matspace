classdef test_quat_mult < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_mult function with the following cases:
    %     Nominal (x2 different quats)
    %     Negative scalar component
    %     Reverse order
    %     Quat array times scalar (x2 orders)
    %     Quat array times array
    %     Null (different null size and order permutations)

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
            import matspace.quaternions.quat_mult
            self.verifyEqual(quat_mult(self.q1, self.q2), self.q4, AbsTol=1e-14);
            self.verifyEqual(quat_mult(self.q2, self.q3), self.q5, AbsTol=1e-14);
        end

        function test_negative_scalar(self)
            quat = matspace.quaternions.quat_mult(self.q6, self.q6);
            self.verifyEqual(quat, matspace.quaternions.quat_inv(self.q6), AbsTol=1e-14);
        end

        function test_reverse(self)
            import matspace.quaternions.quat_inv
            import matspace.quaternions.quat_mult
            quat1 = quat_mult(self.q2, self.q1);
            quat2 = quat_inv(quat_mult(quat_inv(self.q1), quat_inv(self.q2)));
            self.verifyEqual(quat1, quat2, AbsTol=1e-14);
        end

        function test_array_scalar(self)
            import matspace.quaternions.quat_mult
            quat = quat_mult([self.q1, self.q2], self.q2);
            self.verifyEqual(quat, [self.q4, quat_mult(self.q2, self.q2)], AbsTol=1e-14);
            quat = quat_mult(self.q1, [self.q2, self.q3]);
            self.verifyEqual(quat, [self.q4, quat_mult(self.q1, self.q3)], AbsTol=1e-14);
            quat = quat_mult(self.q6, [self.q6, self.q6]);
            self.verifyEqual(quat, repmat(matspace.quaternions.quat_inv(self.q6), 1, 2), AbsTol=1e-14);
        end

        function test_array(self)
            quat = matspace.quaternions.quat_mult([self.q1, self.q2], [self.q2, self.q3]);
            self.verifyEqual(quat, [self.q4, self.q5], AbsTol=1e-14);
        end

        function test_null_input(self)
            import matspace.quaternions.quat_mult
            nulls = {[], zeros(4, 0)};
            for i = 1:2
                self.verifyEqual(quat_mult(nulls{i}, self.q2), zeros(4, 0));
                self.verifyEqual(quat_mult(self.q1, nulls{i}), zeros(4, 0));
                for j = 1:2
                    self.verifyEqual(quat_mult(nulls{i}, nulls{j}), zeros(4, 0));
                end
            end
        end
    end
end