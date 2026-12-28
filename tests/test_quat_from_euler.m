classdef test_quat_from_euler < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the quat_from_euler function with the following cases:
    %     Nominal (x2 different values)
    %     Default sequence
    %     Repeated axis
    %     Shorter than normal sequence
    %     Single rotation sequence
    %     Longer than normal rotation sequence
    %     Array cases (2D, and 3D for error)
    %     Size mismatch (error)

    properties
        a,
        b,
        seq,
        quat,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.a    = [0.01; 0.02; 0.03];
            self.b    = [0.04; 0.05; 0.06];
            self.seq  = [3 2 1];
            self.quat = [...
                0.01504849339106273, 0.03047981971577183; ...
                0.00992359026518427, 0.02438146830593914; ...
                0.00514915671110731, 0.02073308095970308; ...
                0.99982426025180660, 0.99902285456703090];
        end
    end

    methods (Test)
        function test_nominal(self)
            quat = matspace.quaternions.quat_from_euler(self.a, self.seq);
            self.verifyEqual(quat, self.quat(:, 1), AbsTol=1e-14);
            quat = matspace.quaternions.quat_from_euler(self.b, self.seq);
            self.verifyEqual(quat, self.quat(:, 2), AbsTol=1e-14);
        end

        function test_default_seq(self)
            import matspace.quaternions.qrot
            import matspace.quaternions.quat_mult
            quat = matspace.quaternions.quat_from_euler(self.a);
            exp = quat_mult(quat_mult(qrot(3, self.a(1)), qrot(1, self.a(2))), qrot(2, self.a(3)));
            self.verifyEqual(quat, exp, AbsTol=1e-14);
        end

        function test_repeated(self)
            quat = matspace.quaternions.quat_from_euler([self.a; self.a], [1 1 1 1 1 1]);
            self.verifyEqual(quat, matspace.quaternions.qrot(1, 2 * sum(self.a)), AbsTol=1e-14);
        end

        function test_short(self)
            import matspace.quaternions.qrot
            quat = matspace.quaternions.quat_from_euler(self.a(1:2), self.seq(1:2));
            exp = matspace.quaternions.quat_mult(qrot(self.seq(1), self.a(1)), qrot(self.seq(2), self.a(2)));
            self.verifyEqual(quat, exp, AbsTol=1e-14);
        end

        function test_single(self)
            quat = matspace.quaternions.quat_from_euler(0.01, 3);
            self.verifyEqual(quat, matspace.quaternions.qrot(3, 0.01), AbsTol=1e-14);
        end

        function test_long(self)
            quat = matspace.quaternions.quat_from_euler([self.a; self.b], [self.seq, self.seq]);
            exp = matspace.quaternions.quat_mult(self.quat(:, 1), self.quat(:, 2));
            self.verifyEqual(quat, exp, AbsTol=1e-14);
        end

        function test_array(self)
            quat = matspace.quaternions.quat_from_euler([self.a, self.b], self.seq);
            self.verifyEqual(quat, self.quat, AbsTol=1e-14);
        end

        function test_bad_3d_array(self)
            self.verifyError(@() matspace.quaternions.quat_from_euler(zeros(3, 3, 2)), 'MATLAB:validation:IncompatibleSize');
        end

        function test_size_mismatch(self)
            self.verifyError(@() matspace.quaternions.quat_from_euler(0.01), 'matspace:quaternions:SizeMismatch');
            self.verifyError(@() matspace.quaternions.quat_from_euler(self.a, [3 2]), 'matspace:quaternions:SizeMismatch');
        end
    end
end