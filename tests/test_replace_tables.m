classdef test_replace_tables < matlab.unittest.TestCase

    % Tests the replace_tables function with the following cases:
    %     Nominal
    %     No matching table
    %     No label

    properties
        text,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.text = ["Before"; "\begin{table}[H]"; "A"; "\label{tab:one}"; "\end{table}"; "After"];
        end
    end

    methods (Test)
        function test_nominal(self)
            tables = matspace.latex.parse_tables(self.text);
            tables(1).text = [tables(1).text(1); "New"; "Lines"; tables(1).text(3:end)];
            new_text = matspace.latex.replace_tables(self.text, tables);
            self.verifyEqual(new_text, [self.text(1:2); "New"; "Lines"; self.text(4:end)]);
        end

        function test_no_match(self)
            tables = matspace.latex.parse_tables(self.text);
            tables(1).name = 'tab:other';
            tables(1).text(2) = "New";
            self.verifyEqual(matspace.latex.replace_tables(self.text, tables), self.text);
        end

        function test_no_label(self)
            self.text(4) = "no label";
            tables = matspace.latex.parse_tables(self.text);
            tables(1).text(2) = "New";
            self.verifyEqual(matspace.latex.replace_tables(self.text, tables), self.text);
        end
    end
end