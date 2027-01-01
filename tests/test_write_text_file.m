classdef test_write_text_file < matlab.unittest.TestCase

    % Tests the write_text_file function with the following cases:
    %     Multiple lines
    %     Character array
    %     No lines
    %     Bad file

    properties
        filename,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.filename = [tempname, '.txt'];
        end
    end

    methods (TestMethodTeardown)
        function teardown(self)
            if isfile(self.filename)
                delete(self.filename);
            end
        end
    end

    methods (Test)
        function test_lines(self)
            text = ["Some text"; ""; "100% \n literal"];
            matspace.utils.write_text_file(self.filename, text);
            self.verifyEqual(matspace.utils.read_text_file(self.filename), text);
        end

        function test_char(self)
            matspace.utils.write_text_file(self.filename, 'One line');
            self.verifyEqual(fileread(self.filename), 'One line');
        end

        function test_no_lines(self)
            matspace.utils.write_text_file(self.filename, strings(0, 1));
            self.verifyTrue(isfile(self.filename));
            self.verifyEmpty(fileread(self.filename));
        end

        function test_bad_file(self)
            bad_file = fullfile(self.filename, 'not_a_folder', 'file.txt');
            self.verifyError(@() matspace.utils.write_text_file(bad_file, 'text'), 'matspace:utils:BadFileOpen');
        end
    end
end