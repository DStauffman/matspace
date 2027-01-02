function [data] = load_hdf5(filename, base)

% LOAD_HDF5  loads the data from an HDF5 file into a MATLAB struct.
%
% Summary:
%     Loads each dataset directly within the given group, but not any groups nested below it.  Vectors are
%     returned as columns, and matrices (or larger arrays) have their dimensions reversed, as HDF5 stores the data by rows.
%
% Input:
%     filename : (row) filename to load [char]
%     base ... : |opt| (row) group within the file to load, default is '/self' [char]
%
% Output:
%     data : (struct) data from the file, with one field for each dataset
%
% Prototype:
%     filename = fullfile(matspace.paths.get_root_dir(), 'data', 'seeds.hdf5');
%     data = matspace.utils.load_hdf5(filename, '/');
%     assert(all(data.seeds(1:5) == [27713; 53319; 35561; 29419; 31308]));
%
% Change Log:
%     1.  Written by David C. Stauffer in July 2022.
%     2.  Updated by David C. Stauffer in December 2026 to load arrays with more than three dimensions, and groups without datasets.

% arguments
arguments
    filename (1, :) char
    base (1, :) = '/self'
end

% open the file and find the datasets
info = h5info(filename, base);
if isempty(info.Datasets)
    datasets = strings(1, 0);
else
    datasets = string({info.Datasets(:).Name});
end

% initialize the output structure
data = struct();

% loop through embedded datasets
for i = 1:length(datasets)
    key = datasets{i};
    this_set = base + "/" + key;
    this_data = h5read(filename, this_set);
    size_data = size(this_data);
    if length(size_data) < 3
        if ischar(this_data)
            data.(key) = this_data;
        elseif size_data(1) == 1 || size_data(2) == 1
            data.(key) = this_data(:);
        else
            % TODO: HDF5 is row-wise data, so transpose
            data.(key) = transpose(this_data);
        end
    else
        % HDF5 is row-wise data, so transpose
        data.(key) = permute(this_data, length(size_data):-1:1);
    end
end