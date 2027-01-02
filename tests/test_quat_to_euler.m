classdef test_quat_to_euler < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_to_euler function with the following cases:
    %     Nominal
    %     Zero quat
    %     All valid sequences
    %     All invalid sequences
    %     Bad length sequence
    %     All valid sequences with a combined rotation

    properties
        valid_sequences,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.valid_sequences = perms(1:3);
        end
    end

    methods (Test)
        function test_nominal(self)
            quat = [0 0 sqrt(2)/2; 1 0 0; 0 1 0; 0 0 sqrt(2)/2];
            euler = matspace.quaternions.quat_to_euler(quat, [3 1 2]);
            self.verifyEqual(euler, [0 -pi 0; 0 0 -pi/2; pi 0 0], AbsTol=1e-14);
        end

        function test_zero_quat(self)
            euler = matspace.quaternions.quat_to_euler([0; 0; 0; 1]);
            self.verifyEqual(euler, zeros(3, 1));
        end

        function test_all_valid(self)
            for seq = self.valid_sequences'
                euler = matspace.quaternions.quat_to_euler([0; 0; 0; 1], seq');
                self.verifyEqual(euler, zeros(3, 1));
            end
        end

        function test_all_invalid(self)
            [a, b, c] = ndgrid(1:3, 1:3, 1:3);
            bad_sequences = setdiff([a(:), b(:), c(:)], self.valid_sequences, 'rows');
            self.verifySize(bad_sequences, [21 3]);
            for seq = bad_sequences'
                self.verifyError(@() matspace.quaternions.quat_to_euler([0; 0; 0; 1], seq'), 'matspace:quaternions:BadEulerSequence');
            end
        end

        function test_bad_sequence(self)
            self.verifyError(@() matspace.quaternions.quat_to_euler([0; 0; 0; 1], [1 2]), 'MATLAB:validation:IncompatibleSize');
        end

        function test_all_valid_angles(self)
            import matspace.quaternions.qrot
            import matspace.quaternions.quat_mult
            angles = [0.3; -0.5; 1.2];
            for seq = self.valid_sequences'
                % Note: these angles have the opposite sign of the ones for qrot, rot and quat_from_euler
                quat = quat_mult(quat_mult(qrot(seq(1), -angles(1)), qrot(seq(2), -angles(2))), qrot(seq(3), -angles(3)));
                euler = matspace.quaternions.quat_to_euler(quat, seq');
                self.verifyEqual(euler, angles, mat2str(seq'), AbsTol=1e-14);
            end
        end
    end
end