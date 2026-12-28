classdef test_quat_to_dcm < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_to_dcm function with the following cases:
    %     Nominal

    methods (Test)
        function test_nominal(self)
            dcm = matspace.quaternions.quat_to_dcm([0.5; -0.5; 0.5; 0.5]);
            self.verifyEqual(dcm, [0 0 1; -1 0 0; 0 -1 0], AbsTol=1e-12);
        end
    end
end