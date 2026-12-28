classdef test_quat_interp_single < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_interp_single function with the following cases:
    %     Nominal
    %     Extrapolation

    properties
        time,
        quat,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.time = [1 3 5];
            self.quat = matspace.quaternions.qrot(1, [0, pi/2, pi]);
        end
    end

    methods (Test)
        function test_nominal(self)
            import matspace.quaternions.qrot
            import matspace.quaternions.quat_interp_single
            self.verifyEqual(quat_interp_single(self.time(1:2), self.quat(:, 1:2), 1), qrot(1, 0), AbsTol=1e-14);
            self.verifyEqual(quat_interp_single(self.time(1:2), self.quat(:, 1:2), 2), qrot(1, pi/4), AbsTol=1e-14);
            self.verifyEqual(quat_interp_single(self.time(2:3), self.quat(:, 2:3), 4.5), qrot(1, 3.5/4*pi), AbsTol=1e-14);
            % Note: either sign is valid for a rotation of exactly pi
            qout = quat_interp_single(self.time(2:3), self.quat(:, 2:3), 5);
            self.verifyEqual(qout * sign(qout(1)), qrot(1, pi), AbsTol=1e-14);
        end

        function test_extrapolation(self)
            self.verifyError(@() matspace.quaternions.quat_interp_single(self.time(1:2), self.quat(:, 1:2), 10), ...
                'matspace:QInterpBadTimeBounds');
        end
    end
end