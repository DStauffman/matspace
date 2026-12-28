classdef test_dms2d < matlab.unittest.TestCase

% Tests the dms2d function with the following cases:
%     Scalar usage
%     Nominal
%     Negative
%     Small (and negative)
%     Bad size

    properties
        deg,
        dms,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.deg = [0 15.508333333333333 30.253333333333333 181.3416666666666666 359.66666944444444444 362.2670833333333333];
            self.dms = [0 15 30 181  359  361;...
                        0 30 15  20   40   75; ...
                        0 30 12  30 0.01 61.5];
        end
    end

    methods (Test)
        function test_scalar(self)
            for i = 1:length(self.deg)
                out = matspace.units.dms2d(self.dms(:,i));
                self.verifyEqual(out, self.deg(i), AbsTol=1e-14);
            end
        end

        function test_nominal(self)
            out = matspace.units.dms2d(self.dms);
            self.verifyEqual(out, self.deg, AbsTol=1e-14);
        end

        function test_negative(self)
            out = matspace.units.dms2d([-38; 27; 15]);
            self.assumeEqual(out, -38.4541666666666666, ...
                'Known difference from Python, the minutes and seconds are always added.', AbsTol=1e-11);
        end

        function test_small(self)
            out = matspace.units.dms2d([0; 15; 0]);
            self.verifyEqual(out, 0.25, AbsTol=1e-14);
        end

        function test_small_negative(self)
            out = matspace.units.dms2d([-0; 15; 0]);
            self.assumeEqual(out, -0.25, 'Known difference from Python, negative zero degrees is ignored.', AbsTol=1e-11);
        end

        function test_bad_size(self)
            self.verifyError(@() matspace.units.dms2d(zeros(10, 1)), 'MATLAB:validation:IncompatibleSize');
        end
    end
end