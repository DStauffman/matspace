classdef test_quat_norm < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_norm function with the following cases:
    %     Single quat (x3 different quats)
    %     Quat array
    %     Null (x2 different null sizes)
    %     All NaNs
    %     Some NaNs

    properties
        q_inp,
        q_out,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.q_inp = [matspace.quaternions.qrot(1, pi/2), matspace.quaternions.qrot(2, pi/3), [0.1; 0; 0; 1]];
            self.q_out = [sqrt(2)/2 0 0.09950371902099893; 0 0.5 0; 0 0 0; sqrt(2)/2 sqrt(3)/2 0.9950371902099893];
        end
    end

    methods (Test)
        function test_nominal(self)
            for i = 1:3
                self.verifyEqual(matspace.quaternions.quat_norm(self.q_inp(:, i)), self.q_out(:, i), AbsTol=1e-14);
            end
        end

        function test_array(self)
            self.verifyEqual(matspace.quaternions.quat_norm(self.q_inp), self.q_out, AbsTol=1e-14);
        end

        function test_null_input(self)
            self.verifyEqual(matspace.quaternions.quat_norm(zeros(4, 0)), zeros(4, 0));
            self.verifyEqual(matspace.quaternions.quat_norm([]), zeros(4, 0));
        end

        function test_all_nans(self)
            self.verifyEqual(matspace.quaternions.quat_norm(nan(4, 1)), nan(4, 1));
            self.verifyEqual(matspace.quaternions.quat_norm(nan(4, 5)), nan(4, 5));
        end

        function test_some_nans(self)
            % any NaN makes that whole quaternion NaN, without affecting the others
            self.q_inp(2, 3) = nan;
            self.q_out(:, 3) = nan;
            self.verifyEqual(matspace.quaternions.quat_norm(self.q_inp), self.q_out, AbsTol=1e-14);
        end
    end
end