classdef test_dcm_to_quat < matlab.unittest.TestCase

    % Tests the dcm_to_quat function with the following cases:
    %     Nominal
    %     Largest component (each branch of the calculation)
    %     Input shapes
    %     180 degree rotations
    %     Bad sizes

    properties
        quat,
        dcm,
    end

    methods (TestMethodSetup)
        function initialize(self)
            % make each component the largest one in turn, with all the sign combinations of the vector
            self.quat = zeros(4, 0);
            for i = 1:4
                for j = 0:7
                    this_quat    = [0.3; 0.4; 0.5; 0.2];
                    this_quat(i) = 2;
                    signs        = [1 - 2*(dec2bin(j, 3) == '1').'; 1];
                    self.quat(:, end+1) = signs .* this_quat / norm(this_quat);
                end
            end
            self.dcm = zeros(3, 3, size(self.quat, 2));
            for i = 1:size(self.quat, 2)
                self.dcm(:, :, i) = matspace.quaternions.quat_to_dcm(self.quat(:, i));
            end
        end
    end

    methods (Test)
        function test_nominal(self)
            dcm = [1 0 0; 0 cos(pi/3) sin(pi/3); 0 -sin(pi/3) cos(pi/3)];
            q = matspace.quaternions.dcm_to_quat(dcm);
            self.verifyEqual(q, [sin(pi/6); 0; 0; cos(pi/6)], AbsTol=1e-14);
            self.verifyEqual(matspace.quaternions.dcm_to_quat(eye(3)), [0; 0; 0; 1]);
        end

        function test_single(self)
            for i = 1:size(self.quat, 2)
                q = matspace.quaternions.dcm_to_quat(self.dcm(:, :, i));
                self.verifyEqual(q, self.quat(:, i), AbsTol=1e-14);
            end
        end

        function test_multiple(self)
            self.verifyEqual(matspace.quaternions.dcm_to_quat(self.dcm), self.quat, AbsTol=1e-14);
        end

        function test_vectorized(self)
            self.verifyEqual(matspace.quaternions.dcm_to_quat(reshape(self.dcm, 9, [])), self.quat, AbsTol=1e-14);
            self.verifyEqual(matspace.quaternions.dcm_to_quat(reshape(self.dcm(:, :, 1), 9, 1)), self.quat(:, 1), AbsTol=1e-14);
        end

        function test_180_degrees(self)
            % the sign of the quaternion is arbitrary here, but these are all zero or positive
            dcm = cat(3, diag([1 -1 -1]), diag([-1 1 -1]), diag([-1 -1 1]));
            self.verifyEqual(matspace.quaternions.dcm_to_quat(dcm), [eye(3); 0 0 0]);
            for i = 1:3
                self.verifyEqual(matspace.quaternions.dcm_to_quat(dcm(:, :, i)), double((1:4).' == i));
            end
        end

        function test_bad_size(self)
            self.verifyError(@() matspace.quaternions.dcm_to_quat(eye(4)), 'matspace:quaternions:BadDcm');
            self.verifyError(@() matspace.quaternions.dcm_to_quat(zeros(9, 2, 2)), 'matspace:quaternions:BadDcmSize');
        end
    end
end