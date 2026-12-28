classdef test_quat_angle_diff < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_angle_diff function with the following cases:
    %     Nominal (x2)
    %     Array (x3)
    %     Zero diff (x4)
    %     Null (x4)

    properties
        quat1,
        dq1,
        dq2,
        dqq1,
        dqq2,
        theta,
        comp,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.quat1 = [0.5; 0.5; 0.5; 0.5];
            self.dq1   = matspace.quaternions.qrot(1, 0.001);
            self.dq2   = matspace.quaternions.qrot(2, 0.05);
            self.dqq1  = matspace.quaternions.quat_mult(self.dq1, self.quat1);
            self.dqq2  = matspace.quaternions.quat_mult(self.dq2, self.quat1);
            self.theta = [0.001, 0.05];
            self.comp  = [0.001 0; 0 0.05; 0 0];
        end
    end

    methods (Test)
        function test_nominal1(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff(self.quat1, self.dqq1);
            self.verifyEqual(theta, self.theta(1), AbsTol=1e-14);
            self.verifyEqual(comp, self.comp(:, 1), AbsTol=1e-14);
        end

        function test_nominal2(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff(self.quat1, self.dqq2);
            self.verifyEqual(theta, self.theta(2), AbsTol=1e-14);
            self.verifyEqual(comp, self.comp(:, 2), AbsTol=1e-14);
        end

        function test_array1(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff([self.dqq1, self.dqq2], self.quat1);
            self.verifyEqual(theta, self.theta, AbsTol=1e-14);
            self.verifyEqual(comp, -self.comp, AbsTol=1e-14);
        end

        function test_array2(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff(self.quat1, [self.dqq1, self.dqq2]);
            self.verifyEqual(theta, self.theta, AbsTol=1e-14);
            self.verifyEqual(comp, self.comp, AbsTol=1e-14);
        end

        function test_array3(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff([self.quat1, self.quat1, self.dqq1, self.dqq2], ...
                [self.dqq1, self.dqq2, self.quat1, self.quat1]);
            self.verifyEqual(theta, self.theta([1 2 1 2]), AbsTol=1e-14);
            self.verifyEqual(comp, [self.comp, -self.comp], AbsTol=1e-14);
        end

        function test_zero_diff1(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff(self.quat1, self.quat1);
            self.verifyEqual(theta, 0, AbsTol=1e-14);
            self.verifyEqual(comp, zeros(3, 1), AbsTol=1e-14);
        end

        function test_zero_diff2(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff(self.quat1, [self.quat1, self.quat1]);
            self.verifyEqual(theta, zeros(1, 2), AbsTol=1e-14);
            self.verifyEqual(comp, zeros(3, 2), AbsTol=1e-14);
        end

        function test_zero_diff3(self)
            [theta, comp] = matspace.quaternions.quat_angle_diff([self.quat1, self.quat1], self.quat1);
            self.verifyEqual(theta, zeros(1, 2), AbsTol=1e-14);
            self.verifyEqual(comp, zeros(3, 2), AbsTol=1e-14);
        end

        function test_zero_diff4(self)
            temp = [self.quat1, self.dq1, self.dq2, self.dqq1, self.dqq2];
            [theta, comp] = matspace.quaternions.quat_angle_diff(temp, temp);
            self.verifyEqual(theta, zeros(1, 5), AbsTol=1e-14);
            self.verifyEqual(comp, zeros(3, 5), AbsTol=1e-14);
        end

        function test_null_second(self)
            for null = {[], zeros(4, 0)}
                [theta, comp] = matspace.quaternions.quat_angle_diff(self.quat1, null{1});
                self.verifySize(theta, [1 0]);
                self.verifySize(comp, [3 0]);
            end
        end

        function test_null_first(self)
            for null = {[], zeros(4, 0)}
                [theta, comp] = matspace.quaternions.quat_angle_diff(null{1}, self.quat1);
                self.verifySize(theta, [1 0]);
                self.verifySize(comp, [3 0]);
            end
        end
    end
end