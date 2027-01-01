classdef test_compute_att_fit < matlab.unittest.TestCase

    % Tests the compute_att_fit function with the following cases:
    %     Nominal
    %     NaNs
    %     Mismatched sizes

    properties
        angles,
        q_A_B,
        q_A,
        q_B,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.angles = [0.01; 0.1; -0.5];
            self.q_A_B  = matspace.quaternions.quat_from_euler(-self.angles, [1 2 3]);
            self.q_B    = matspace.quaternions.quat_from_euler([0.1; -0.2; 0.3] .* (1:10), [1 2 3]);
            self.q_A    = matspace.quaternions.quat_mult(self.q_A_B, self.q_B);
        end
    end

    methods (Test)
        function test_nominal(self)
            [q_A_B, angles, rms_err] = matspace.quaternions.compute_att_fit(self.q_A, self.q_B);
            self.verifyEqual(q_A_B, self.q_A_B, AbsTol=1e-14);
            self.verifyEqual(angles, self.angles, AbsTol=1e-14);
            self.verifyEqual(rms_err, 0, AbsTol=1e-14);
        end

        function test_nans(self)
            self.q_A(:, 3)      = nan;
            self.q_B(:, [5 10]) = nan;
            q_A_B = self.verifyWarning(@() matspace.quaternions.compute_att_fit(self.q_A, self.q_B), 'matspace:quaternions:DroppedNans');
            self.verifyEqual(q_A_B, self.q_A_B, AbsTol=1e-14);
            [~, id] = lastwarn();
            self.verifyEqual(id, 'matspace:quaternions:DroppedNans');
            self.verifySubstring(lastwarn(), 'Dropped 3 quaternions');
        end

        function test_no_warning(self)
            self.verifyWarningFree(@() matspace.quaternions.compute_att_fit(self.q_A, self.q_B));
        end

        function test_bad_sizes(self)
            self.verifyError(@() matspace.quaternions.compute_att_fit(self.q_A, self.q_B(:, 1:5)), 'matspace:quaternions:SizeMismatch');
        end
    end
end