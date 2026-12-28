classdef test_compare_two_structures < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the compare_two_structures function with the following cases:
    %     Same
    %     Different
    %     Names
    %     Suppressed output

    properties
        s1,
        s2,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.s1 = struct(a=1, b=2, c=3, e=struct(key1=1));
            self.s2 = struct(a=1, b=5, d=6, e=struct(key1=1));
        end
    end

    methods (Test)
        function test_good_comparison(self)
            [text, is_same] = evalc('matspace.utils.compare_two_structures(self.s1, self.s1)');
            self.verifyTrue(is_same);
            self.verifySubstring(text, 'are the same');
        end

        function test_bad_comparison(self)
            [text, is_same] = evalc('matspace.utils.compare_two_structures(self.s1, self.s2)');
            self.verifyFalse(is_same);
            self.verifySubstring(text, 'are not the same');
        end

        function test_names(self)
            [text, is_same] = evalc('matspace.utils.compare_two_structures(self.s2, self.s2, false, {''Struct 1'', ''Struct 2''})');
            self.verifyTrue(is_same);
            self.verifySubstring(text, 'Struct 1');
            self.verifySubstring(text, 'Struct 2');
        end

        function test_suppression(self)
            [text, is_same] = evalc('matspace.utils.compare_two_structures(self.s1, self.s2, true)');
            self.verifyFalse(is_same);
            self.verifyEmpty(text);
        end
    end
end