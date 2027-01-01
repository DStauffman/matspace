classdef test_generic_bin_cat < matlab.unittest.TestCase

    % Tests the generic_bin_cat function with the following cases:
    %     Nominal
    %     Order of the files
    %     Missing file
    %     Bad output file

    properties
        folder,
        filename,
        location,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.folder   = tempname;
            self.filename = fullfile(self.folder, 'out.bin');
            self.location = fullfile(self.folder, 'input_');
            mkdir(self.folder);
            data = {[1 2 3], [0 255], 7};
            for i = 1:length(data)
                fid = fopen([self.location, num2str(i, '%03i'), '.bin'], 'w');
                fwrite(fid, data{i}, 'uint8');
                fclose(fid);
            end
        end
    end

    methods (TestMethodTeardown)
        function teardown(self)
            rmdir(self.folder, 's');
        end
    end

    methods
        function data = read(self)
            % reads the resulting file
            fid = fopen(self.filename, 'r');
            data = fread(fid, inf, '*uint8');
            fclose(fid);
        end
    end

    methods (Test)
        function test_nominal(self)
            text = evalc('matspace.utils.generic_bin_cat(self.filename, self.location, 1:3);');
            self.verifySubstring(text, 'Appending file 3');
            self.verifyEqual(self.read(), uint8([1 2 3 0 255 7]).');
        end

        function test_order(self)
            evalc('matspace.utils.generic_bin_cat(self.filename, self.location, [3 1]);');
            self.verifyEqual(self.read(), uint8([7 1 2 3]).');
        end

        function test_missing_file(self)
            % should warn, but continue with the other files
            lastwarn('');
            evalc('matspace.utils.generic_bin_cat(self.filename, self.location, [1 9 3]);');
            [~, id] = lastwarn();
            self.verifyEqual(id, 'matspace:utils:FileNotFound');
            self.verifyEqual(self.read(), uint8([1 2 3 7]).');
        end

        function test_bad_output(self)
            lastwarn('');
            bad_file = fullfile(self.folder, 'not_a_folder', 'out.bin'); %#ok<NASGU>
            evalc('matspace.utils.generic_bin_cat(bad_file, self.location, 1);');
            [~, id] = lastwarn();
            self.verifyEqual(id, 'matspace:utils:BadFileOpen');
        end
    end
end