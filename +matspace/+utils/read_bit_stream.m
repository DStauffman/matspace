function [] = read_bit_stream(fid, nlines, reset)

% READ_BIT_STREAM  reads in a stream of bits and displays potential outputs.
%
% Summary:
%     Designed as a debug tool for use exploring unknown binary data.
%
% Input:
%     fid    : (scalar) file identifier [numeric]
%     nlines : (scalar) number of 64 bit fields to read [numeric]
%     reset  : (true/false) flag to go back to the original place in the file [bool]
%
% Output:
%     (NONE) - displays results to the command window
%
% Prototype:
%     fid    = fopen(fullfile(matspace.paths.get_root_dir(), 'data', 'seeds.bin'), 'r', 'ieee-be');
%     nlines = 10;
%     reset  = false;
%     matspace.utils.read_bit_stream(fid, nlines, reset);
%     fclose(fid);
%
% Change Log:
%     1.  Written by David C. Stauffer in May 2009.
%     2.  Updated by David C. Stauffer in April 2020 to put into a package.
%     3.  Updated in December 2026 to handle partial packets and to always reset to the original place.

%% Read bit stream
start = ftell(fid);
for i = 1:nlines
    % read as bit stream
    bin_str = zeros(1, 64);
    % check for end of file
    [~, bytes_read] = fread(fid, 8, 'uint8');
    if bytes_read == 0
        disp('The end of the file was reached.');
        break
    end
    if bytes_read < 8
        fprintf('A final partial packet of %i bytes was found.\n', bytes_read);
        break
    end
    fseek(fid, -8, 'cof');
    for j = 1:64
        bin_str(j) = dec2bin(abs(fread(fid, 1, 'bit1')), 1);
    end
    fseek(fid, -8, 'cof');
    % read as uint32
    uin1 = fread(fid, 1, 'uint32');
    uin2 = fread(fid, 1, 'uint32');
    fseek(fid, -8, 'cof');
    % read as int32
    int1 = fread(fid, 1, 'int32');
    int2 = fread(fid, 1, 'int32');
    fseek(fid, -8, 'cof');
    % read as float32
    flt1 = fread(fid, 1, 'float32');
    flt2 = fread(fid, 1, 'float32');
    fseek(fid, -8, 'cof');
    % read as double
    dble = fread(fid, 1, 'double');
    % display results
    disp([char(bin_str(1:32)),' ',char(bin_str(33:64)),' = ']);
    fprintf('uint32 = ');
    disp([uin1 uin2]);
    fprintf('int32  = ');
    disp([int1 int2]);
    fprintf('float  = ');
    disp([flt1 flt2]);
    fprintf('double = ');
    disp(dble);
end
if reset
    fseek(fid, start, 'bof');
end