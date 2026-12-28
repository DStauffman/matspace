classdef test_quat_inv < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_inv function with the following cases:
    %     Single quat (x2 different quats)
    %     Quat array
    %     Null (x2 different null sizes)
    %     NaNs

    properties
        q_inp,
        q_out,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.q_inp = [matspace.quaternions.qrot(1, pi/2), matspace.quaternions.qrot(2, pi/3)];
            self.q_out = [-sqrt(2)/2 0; 0 -0.5; 0 0; sqrt(2)/2 sqrt(3)/2];
        end
    end

    methods (Test)
        function test_single_quat(self)
            self.verifyEqual(matspace.quaternions.quat_inv(self.q_inp(:, 1)), self.q_out(:, 1), AbsTol=1e-14);
            self.verifyEqual(matspace.quaternions.quat_inv(self.q_inp(:, 2)), self.q_out(:, 2), AbsTol=1e-14);
        end

        function test_quat_array(self)
            self.verifyEqual(matspace.quaternions.quat_inv(self.q_inp), self.q_out, AbsTol=1e-14);
        end

        function test_null_input(self)
            self.verifyEqual(matspace.quaternions.quat_inv(zeros(4, 0)), zeros(4, 0));
            self.verifyEqual(matspace.quaternions.quat_inv([]), zeros(4, 0));
        end

        function test_all_nans(self)
            self.verifyEqual(matspace.quaternions.quat_inv(nan(4, 1)), nan(4, 1));
            self.verifyEqual(matspace.quaternions.quat_inv(nan(4, 5)), nan(4, 5));
            self.q_inp(:, 1) = nan;
            self.q_out(:, 1) = nan;
            self.verifyEqual(matspace.quaternions.quat_inv(self.q_inp), self.q_out, AbsTol=1e-14);
        end
    end
end