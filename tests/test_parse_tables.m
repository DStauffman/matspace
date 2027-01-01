classdef test_parse_tables < matlab.unittest.TestCase

    % Tests the parse_tables function with the following cases:
    %     Nominal
    %     No tables
    %     No label

    properties
        text,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.text = ["Before"; "\begin{table}[H]"; "A"; "\label{tab:one}"; "\end{table}"; "Between"; ...
                "\begin{table}[H]"; "B"; "\label{tab:two}"; "\end{table}"; "After"];
        end
    end

    methods (Test)
        function test_nominal(self)
            tables = matspace.latex.parse_tables(self.text);
            self.verifyLength(tables, 2);
            self.verifyEqual({tables.name}, {'tab:one', 'tab:two'});
            self.verifyEqual([tables.start], [2 7]);
            self.verifyEqual([tables.final], [5 10]);
            self.verifyEqual(tables(2).text, self.text(7:10));
        end

        function test_no_tables(self)
            self.verifyEmpty(matspace.latex.parse_tables(["Some"; "text"]));
        end

        function test_no_label(self)
            self.text([4 9]) = "no label";
            tables = matspace.latex.parse_tables(self.text);
            self.verifyEqual({tables.name}, {'', ''});
        end

        function test_second_without_label(self)
            % must not use the label from the previous table
            self.text(9) = "no label";
            tables = matspace.latex.parse_tables(self.text);
            self.verifyEqual({tables.name}, {'tab:one', ''});
        end

        function test_bad_label(self)
            self.text(4) = "\label{tab:one";
            self.verifyError(@() matspace.latex.parse_tables(self.text), 'matspace:latex:BadLabel');
        end
    end
end