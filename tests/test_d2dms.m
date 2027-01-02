classdef test_d2dms < matlab.unittest.TestCase

% Tests the d2dms function with the following cases:
%     Scalar usage
%     Nominal
%     Negative
%     Small (and negative)
%     Round trip
%     Bad size

    properties
        deg,
        dms,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.deg = [0 15.508333333333333 30.253333333333333 181.3416666666666666 359.66666944444444444 362.2670833333333333];
            self.dms = [0 15 30 181  359  362;...
                        0 30 15  20   40   16; ...
                        0 30 12  30 0.01  1.5];
        end
    end

    methods (Test)
        function test_scalar(self)
            for i = 1:length(self.deg)
                out = matspace.units.d2dms(self.deg(i));
                self.verifyEqual(out, self.dms(:, i), AbsTol=1e-10);
            end
        end

        function test_nominal(self)
            out = matspace.units.d2dms(self.deg);
            self.verifyEqual(out, self.dms, AbsTol=1e-10);
        end

        function test_negative(self)
            out = matspace.units.d2dms(-38.4541666666666666);
            self.verifyEqual(out, [-38; 27; 15], AbsTol=1e-10);
        end

        function test_small(self)
            out = matspace.units.d2dms(0.25);
            self.verifyEqual(out, [0; 15; 0], AbsTol=1e-10);
        end

        function test_small_negative(self)
            out = matspace.units.d2dms(-0.25);
            self.verifyEqual(out, [0; 15; 0], AbsTol=1e-10);
            self.verifyEqual(1 / out(1), -inf); % should be negative zero
        end

        function test_round_trip(self)
            angles = [-self.deg, self.deg, -0.75, -1, -0.001, 0.001];
            out = matspace.units.dms2d(matspace.units.d2dms(angles));
            self.verifyEqual(out, angles, AbsTol=1e-12);
        end

        function test_bad_size(self)
            self.verifyError(@() matspace.units.d2dms(zeros(3, 10)), 'MATLAB:validation:IncompatibleSize');
        end
    end
end