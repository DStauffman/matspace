classdef test_load_hdf5 < matlab.unittest.TestCase

    % Tests the load_hdf5 function with the following cases:
    %     Seeds file
    %     Vectors
    %     Matrices
    %     Larger arrays
    %     Strings
    %     Default group
    %     No datasets
    %     Errors

    properties
        folder,
        filename,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.folder   = tempname;
            self.filename = fullfile(self.folder, 'data.hdf5');
            mkdir(self.folder);
        end
    end

    methods (TestMethodTeardown)
        function teardown(self)
            rmdir(self.folder, 's');
        end
    end

    methods
        function write(self, name, data)
            % writes one dataset to the file
            h5create(self.filename, name, size(data));
            h5write(self.filename, name, data);
        end
    end

    methods (Test)
        function test_seeds(self)
            data = matspace.utils.load_hdf5(fullfile(matspace.paths.get_root_dir(), 'data', 'seeds.hdf5'), '/');
            self.verifyEqual(double(data.seeds(1:5)), [27713; 53319; 35561; 29419; 31308]);
        end

        function test_vectors(self)
            self.write('/self/x', 1:5);
            self.write('/self/y', (1:5).');
            self.write('/self/z', 3);
            data = matspace.utils.load_hdf5(self.filename);
            self.verifyEqual(data, struct(x=(1:5).', y=(1:5).', z=3));
        end

        function test_matrix(self)
            self.write('/self/x', [1 2 3; 4 5 6]);
            data = matspace.utils.load_hdf5(self.filename, '/self');
            self.verifyEqual(data.x, [1 4; 2 5; 3 6]);
        end

        function test_larger_arrays(self)
            x = reshape(1:24, 2, 3, 4);
            y = reshape(1:120, 2, 3, 4, 5);
            self.write('/self/x', x);
            self.write('/self/y', y);
            data = matspace.utils.load_hdf5(self.filename);
            self.verifySize(data.x, [4 3 2]);
            self.verifyEqual(data.x(4, 3, 1), x(1, 3, 4));
            self.verifySize(data.y, [5 4 3 2]);
            self.verifyEqual(data.y(5, 1, 3, 2), y(2, 3, 1, 5));
        end

        function test_strings(self)
            h5create(self.filename, '/self/x', [1 2], Datatype='string');
            h5write(self.filename, '/self/x', ["ab" "cde"]);
            data = matspace.utils.load_hdf5(self.filename);
            self.verifyEqual(data.x, ["ab"; "cde"]);
        end

        function test_groups(self)
            % only loads the datasets directly within the group
            self.write('/a/x', 1);
            self.write('/a/b/y', 2);
            self.verifyEqual(matspace.utils.load_hdf5(self.filename, '/a'), struct(x=1));
            self.verifyEqual(matspace.utils.load_hdf5(self.filename, '/a/b'), struct(y=2));
        end

        function test_no_datasets(self)
            self.write('/a/b/y', 2);
            self.verifyEqual(matspace.utils.load_hdf5(self.filename, '/a'), struct());
        end

        function test_errors(self)
            self.verifyError(@() matspace.utils.load_hdf5(self.filename), ?MException);
            self.write('/a/x', 1);
            self.verifyError(@() matspace.utils.load_hdf5(self.filename, '/bad'), ?MException);
        end
    end
end