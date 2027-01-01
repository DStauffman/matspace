classdef test_get_classification < matlab.unittest.TestCase

    % Tests the get_classification function with the following cases:
    %     Classifications
    %     Caveats
    %     Empty
    %     Strings
    %     Bad classification

    methods (Test)
        function test_nominal(self)
            text = {'U', 'UNCLASSIFIED', 'C', 'CONFIDENTIAL', 'S', 'SECRET', 'T', 'TOP SECRET', 'TS'};
            exp  = {'U', 'U', 'C', 'C', 'S', 'S', 'T', 'T', 'T'};
            for i = 1:length(text)
                [classification, caveat] = matspace.plotting.get_classification(text{i});
                self.verifyEqual(classification, exp{i});
                self.verifyEqual(caveat, '');
            end
        end

        function test_caveats(self)
            [classification, caveat] = matspace.plotting.get_classification('UNCLASSIFIED//MADE UP CAVEAT//TWO');
            self.verifyEqual(classification, 'U');
            self.verifyEqual(caveat, '//MADE UP CAVEAT//TWO');
        end

        function test_empty(self)
            for text = {'', "", []}
                [classification, caveat] = matspace.plotting.get_classification(text{1});
                self.verifyEqual(classification, '');
                self.verifyEqual(caveat, '');
            end
        end

        function test_string(self)
            [classification, caveat] = matspace.plotting.get_classification("UNCLASSIFIED//MADE UP CAVEAT");
            self.verifyEqual(classification, 'U');
            self.verifyEqual(caveat, '//MADE UP CAVEAT');
        end

        function test_bad(self)
            self.verifyError(@() matspace.plotting.get_classification('X'), 'matspace:plotting:BadClassification');
            self.verifyError(@() matspace.plotting.get_classification('u'), 'matspace:plotting:BadClassification');
        end
    end
end