classdef test_compare_two_structures < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the compare_two_structures function with the following cases:
    %     Same
    %     Different
    %     Names
    %     Suppressed output
    %     Displayed differences
    %     RMS of multiple elements
    %     Nested structures
    %     Fields of different types
    %     Different sizes
    %     Inputs that are not structures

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

        function test_displayed_differences(self)
            text = evalc('matspace.utils.compare_two_structures(self.s1, self.s2, false, {''s1'', ''s2''})');
            lines = strip(splitlines(string(text)));
            self.verifyTrue(any(lines == "'s1' and 's2' do not have the same fields."));
            i = find(lines == "Fields in 's1' that are not in 's2' are:");
            self.verifySubstring(strjoin(lines(i+1:i+2)), '''c''');
            i = find(lines == "Fields in 's2' that are not in 's1' are:");
            self.verifySubstring(strjoin(lines(i+1:i+2)), '''d''');
            self.verifyTrue(any(lines == "Field 'b' differs."));
            self.verifyTrue(any(lines == "RMS difference = 3"));
            self.verifyFalse(any(lines == "Field 'a' differs."));
            self.verifyFalse(any(lines == "Field 'e' differs."));
        end

        function test_rms(self)
            for x = {[3 4], [3; 4], reshape([3 4 3 4], 2, 1, 2)}
                s1 = struct(a=zeros(size(x{1}))); %#ok<NASGU>
                s2 = struct(a=x{1}); %#ok<NASGU>
                text = evalc('matspace.utils.compare_two_structures(s1, s2)');
                self.verifySubstring(text, ['RMS difference = ', num2str(sqrt(12.5))]);
            end
        end

        function test_nested(self)
            s2 = self.s1;
            s2.e.key1 = 2;
            [text, is_same] = evalc('matspace.utils.compare_two_structures(self.s1, s2, false, {''s1'', ''s2''})');
            self.verifyFalse(is_same);
            self.verifySubstring(text, 'Field ''e'' differs.');
            self.verifySubstring(text, '''s1.e'' and ''s2.e'' are not the same.');
            self.verifySubstring(text, 'Field ''key1'' differs.');
        end

        function test_mismatched_types(self)
            self.s1 = struct(a=1, e=struct(key1=1));
            self.s2 = struct(a=1, e=5);
            [text, is_same] = evalc('matspace.utils.compare_two_structures(self.s1, self.s2)');
            self.verifyFalse(is_same);
            self.verifySubstring(text, 'Field ''e'' differs.');
            [~, is_same] = evalc('matspace.utils.compare_two_structures(self.s2, self.s1)');
            self.verifyFalse(is_same);
        end

        function test_different_sizes(self)
            s2 = self.s1;
            s2.b = [2 2];
            [text, is_same] = evalc('matspace.utils.compare_two_structures(self.s1, s2, false, {''s1'', ''s2''})');
            self.verifyFalse(is_same);
            self.verifySubstring(text, '''s1.b'' dimensions are [1 1]');
            self.verifySubstring(text, '''s2.b'' dimensions are [1 2]');
        end

        function test_not_structures(self)
            [text, is_same] = evalc('matspace.utils.compare_two_structures(1, 1)');
            self.verifyTrue(is_same);
            self.verifySubstring(text, 'are the same');
            [~, is_same] = evalc('matspace.utils.compare_two_structures(1, 2)');
            self.verifyFalse(is_same);
        end
    end
end