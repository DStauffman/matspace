classdef test_pathremove < matlab.unittest.TestCase

    % Tests the pathremove function with the following cases:
    %     Default location
    %     Specified location
    %     Exclusions
    %     Partially on the path
    %     Not on the path

    properties
        folder,
        old_path,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.old_path = path;
            self.folder   = tempname;
            mkdir(fullfile(self.folder, 'sub1'));
            mkdir(fullfile(self.folder, 'sub2'));
        end
    end

    methods (TestMethodTeardown)
        function teardown(self)
            path(self.old_path);
            rmdir(self.folder, 's');
        end
    end

    methods (Test)
        function test_default(self)
            root = string(matspace.paths.get_root_dir());
            % remove everything, and then check again with only the root on the path
            for i = 1:2
                addpath(root);
                evalc('matspace.paths.pathremove();');
            end
            established = string(path).split(pathsep);
            addpath(root);
            self.verifyFalse(any(established == root));
        end

        function test_location(self)
            addpath(genpath(self.folder));
            text = evalc('matspace.paths.pathremove(self.folder);');
            self.verifySubstring(text, 'DESCOPED:');
            self.verifyFalse(contains(path, self.folder));
        end

        function test_exclusions(self)
            addpath(genpath(self.folder));
            evalc("matspace.paths.pathremove(self.folder, 'sub2');");
            established = string(path).split(pathsep);
            self.verifyFalse(any(established == fullfile(self.folder, 'sub1')));
            self.verifyTrue(any(established == fullfile(self.folder, 'sub2')));
        end

        function test_partially_on_path(self)
            % folders that are not on the path should not cause warnings
            addpath(fullfile(self.folder, 'sub1'));
            lastwarn('');
            evalc('matspace.paths.pathremove(self.folder);');
            self.verifyEmpty(lastwarn());
            self.verifyFalse(contains(path, self.folder));
        end

        function test_not_on_path(self)
            old_path = path;
            text = evalc('matspace.paths.pathremove(self.folder);');
            self.verifyEmpty(text);
            self.verifyEqual(path, old_path);
        end
    end
end