classdef test_cor_prn < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the cor_prn function with the following cases:
    %     All PRNs
    %     -1 to 1 form
    %     Single shift
    %     Bad form (error)

    methods (Test)
        function test_nominal(self)
            % Note: auto-correlation is symmetric, so half of the shifts cover all of them
            for i = 1:37
                prn = matspace.gps.generate_prn(i);
                cor = matspace.gps.cor_prn(prn, prn, 0:511, 'zero-one');
                self.verifyEqual(cor(1), 1);
                self.verifyLessThan(max(abs(cor(2:end))), 0.1);
            end
        end

        function test_alt_form(self)
            prn = matspace.gps.prn_01_to_m11(matspace.gps.generate_prn(1));
            cor = matspace.gps.cor_prn(prn, prn, 0:1022, 'one-one');
            self.verifyEqual(cor(1), 1);
            self.verifyLessThan(max(abs(cor(2:end))), 0.1);
        end

        function test_scalar_shift(self)
            prn = matspace.gps.generate_prn(1);
            exp = matspace.gps.cor_prn(prn, prn, [0 5], 'zero-one');
            self.verifyEqual(matspace.gps.cor_prn(prn, prn, 0, 'zero-one'), exp(1));
            self.verifyEqual(matspace.gps.cor_prn(prn, prn, 5, 'zero-one'), exp(2));
        end

        function test_bad_form(self)
            prn = matspace.gps.generate_prn(1);
            self.verifyError(@() matspace.gps.cor_prn(prn, prn, 0, 'bad'), 'MATLAB:validators:mustBeMember');
        end
    end
end