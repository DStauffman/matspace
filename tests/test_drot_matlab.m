classdef test_drot_matlab < matlab.unittest.TestCase

    % Tests the drot_matlab function with the following cases:
    %     Nominal
    %     Numerical derivative
    %     Bad axis

    properties (TestParameter)
        axis_num = {1, 2, 3};
    end

    methods (Test)
        function test_nominal(self)
            self.verifyEqual(matspace.vectors.drot_matlab(1, 0), [0 0 0; 0 0 1; 0 -1 0], AbsTol=1e-15);
            self.verifyEqual(matspace.vectors.drot_matlab(3, pi/2), [-1 0 0; 0 -1 0; 0 0 0], AbsTol=1e-15);
        end

        function test_derivative(self, axis_num)
            delta = 1e-5;
            for angle = -3:0.5:3
                exp = (matspace.vectors.rot(axis_num, angle + delta) - matspace.vectors.rot(axis_num, angle - delta)) / (2*delta);
                self.verifyEqual(matspace.vectors.drot_matlab(axis_num, angle), exp, AbsTol=1e-9);
            end
        end

        function test_bad_axis(self)
            self.verifyError(@() matspace.vectors.drot_matlab(4, 0), 'MATLAB:validators:mustBeMember');
        end
    end
end