classdef test_quat_prop < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_prop function with the following cases:
    %     Nominal case
    %     Negative scalar
    %     Cross terms
    %     No renormalization case

    properties
        quat,
        delta_ang,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.quat      = [0; 0; 0; 1];
            self.delta_ang = [0.01; 0.02; 0.03];
        end
    end

    methods (Test)
        function test_nominal(self)
            quat = matspace.quaternions.quat_prop(self.quat, self.delta_ang);
            exp = [0.00499912522962; 0.00999825045924; 0.01499737568886; 0.99982504592411];
            self.verifyEqual(quat, exp, AbsTol=1e-14);
        end

        function test_negative_scalar(self)
            quat = matspace.quaternions.quat_prop([1; 0; 0; 0], self.delta_ang);
            self.verifyGreaterThan(quat(4), 0);
            quat = matspace.quaternions.quat_prop([1; 0; 0; 0], -self.delta_ang);
            self.verifyGreaterThan(quat(4), 0);
        end

        function test_cross_terms(self)
            quat = [0.1; -0.2; 0.3; 0.35];
            delta_ang = [0.1; -0.005; 0.123];
            out = matspace.quaternions.quat_prop(quat, delta_ang, false);
            self.verifyEqual(out, [0.10595; -0.192025; 0.331275; 0.32605], AbsTol=1e-14);
            out = matspace.quaternions.quat_prop(quat, delta_ang);
            exp = [0.20614606650844464; -0.3736215046841348; 0.6445591145123643; 0.6343928738563319];
            self.verifyEqual(out, exp, AbsTol=1e-14);
        end

        function test_no_renorm(self)
            quat = matspace.quaternions.quat_prop(self.quat, self.delta_ang, false);
            self.verifyEqual(quat, [0.005; 0.01; 0.015; 1], AbsTol=1e-14);
        end
    end
end