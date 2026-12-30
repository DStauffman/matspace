classdef test_read_bit_stream < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the read_bit_stream function with the following cases:
    %     Nominal
    %     Little endian
    %     End of file
    %     Partial packet
    %     Reset (with all the lines, past the end of the file, and with a partial packet)
    %     Reset to a location that is not the start of the file

    properties
        data,
    end

    methods (TestMethodSetup)
        function initialize(self)
            % the function uses disp, so the results depend on the display format
            old_format = format;
            self.addTeardown(@() format(old_format));
            format('long', 'g');
            self.data = [0 0 0 3, 255 255 255 253, 63 248 0 0 0 0 0 0]; % big endian uint32([3, 2^32-3]) and 1.5
        end
    end

    methods
        function [lines, position] = read(self, data, endian, nlines, reset) %#ok<INUSD>
            % Write the data to a temporary file, and return the displayed lines and final position
            import matlab.unittest.fixtures.TemporaryFolderFixture
            folder = self.applyFixture(TemporaryFolderFixture);
            filename = fullfile(folder.Folder, 'data.bin');
            fid = fopen(filename, 'w');
            fwrite(fid, data, 'uint8');
            fclose(fid);
            fid = fopen(filename, 'r', endian);
            cleanup = onCleanup(@() fclose(fid));
            text = evalc('matspace.utils.read_bit_stream(fid, nlines, reset)');
            position = ftell(fid);
            lines = splitlines(string(text));
            lines = strip(regexprep(lines(strlength(strip(lines)) > 0), '\s+', ' '));
        end
    end

    methods (Test)
        function test_nominal(self)
            [lines, position] = self.read(self.data, 'ieee-be', 2, false);
            self.verifyLength(lines, 10);
            self.verifyEqual(lines(1), string([repmat('0', 1, 30), '11 ', repmat('1', 1, 30), '01 =']));
            self.verifyEqual(lines(2), "uint32 = 3 4294967293");
            self.verifyEqual(lines(3), "int32 = 3 -3");
            self.verifyEqual(lines(10), "double = 1.5");
            self.verifyEqual(position, 16);
        end

        function test_little_endian(self)
            lines = self.read(typecast(int32([3 -3]), 'uint8'), 'ieee-le', 1, false);
            self.verifyEqual(lines(2), "uint32 = 3 4294967293");
            self.verifyEqual(lines(3), "int32 = 3 -3");
        end

        function test_end_of_file(self)
            [lines, position] = self.read(self.data, 'ieee-be', 5, false);
            self.verifyLength(lines, 11);
            self.verifyEqual(lines(end), "The end of the file was reached.");
            self.verifyEqual(position, 16);
        end

        function test_partial(self)
            lines = self.read(self.data(1:12), 'ieee-be', 5, false);
            self.verifyLength(lines, 6);
            self.verifyEqual(lines(end), "A final partial packet of 4 bytes was found.");
        end

        function test_reset(self)
            [~, position] = self.read(self.data, 'ieee-be', 2, true);
            self.verifyEqual(position, 0);
        end

        function test_reset_past_end(self)
            [~, position] = self.read(self.data, 'ieee-be', 10, true);
            self.verifyEqual(position, 0);
            [~, position] = self.read(self.data(1:12), 'ieee-be', 10, true);
            self.verifyEqual(position, 0);
        end

        function test_reset_partway(self)
            folder = self.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            filename = fullfile(folder.Folder, 'data.bin');
            % all the lines, past the end of the file, and with a partial packet
            for x = {self.data, self.data, self.data(1:12); 2, 10, 10}
                fid = fopen(filename, 'w');
                fwrite(fid, [255 * ones(1, 8), x{1}], 'uint8');
                fclose(fid);
                fid = fopen(filename, 'r', 'ieee-be');
                cleanup = onCleanup(@() fclose(fid));
                fseek(fid, 8, 'bof');
                text = evalc('matspace.utils.read_bit_stream(fid, x{2}, true)');
                self.verifySubstring(text, '4294967293');
                self.verifyEqual(ftell(fid), 8);
                clear('cleanup');
            end
        end
    end
end