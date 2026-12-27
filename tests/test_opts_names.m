classdef test_opts_names < matlab.unittest.TestCase

    % Tests the get_name_one_and_two method of the Opts class with the following cases:
    %     No names
    %     Names from the options
    %     Names from the structures
    %     Names from the arguments
    %     Mixed sources
    %     Structures without names
    %     String names

    properties
        opts,
        kf1,
        kf2,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.opts = matspace.plotting.Opts();
            self.opts.names = ["Opts1", "Opts2"];
            self.kf1 = struct(name='KF1', time=0:10);
            self.kf2 = struct(name='KF2', time=0:10);
        end
    end

    methods
        function verify_names(self, exp_one, exp_two, varargin)
            [name_one, name_two] = self.opts.get_name_one_and_two(varargin{:});
            self.verifyEqual(name_one, exp_one);
            self.verifyEqual(name_two, exp_two);
        end
    end

    methods (Test)
        function test_no_names(self)
            self.opts = matspace.plotting.Opts();
            self.verify_names('', '');
        end

        function test_from_opts(self)
            self.verify_names('Opts1', 'Opts2');
            self.verify_names('Opts1', 'Opts2', NameOne='', NameTwo='', Kf1=[], Kf2=[]);
        end

        function test_from_structures(self)
            self.verify_names('KF1', 'KF2', Kf1=self.kf1, Kf2=self.kf2);
            self.verify_names('KF1', 'KF2', NameOne='', NameTwo='', Kf1=self.kf1, Kf2=self.kf2);
        end

        function test_from_arguments(self)
            self.verify_names('First', 'Second', NameOne='First', NameTwo='Second');
            self.verify_names('First', 'Second', NameOne='First', NameTwo='Second', Kf1=self.kf1, Kf2=self.kf2);
        end

        function test_mixed(self)
            self.verify_names('KF1', 'Second', NameTwo='Second', Kf1=self.kf1);
            self.verify_names('KF1', 'Opts2', Kf1=self.kf1);
            self.verify_names('Opts1', 'KF2', Kf2=self.kf2);
        end

        function test_unnamed_structures(self)
            self.kf1 = rmfield(self.kf1, 'name');
            self.kf2.name = '';
            self.verify_names('Opts1', 'Opts2', Kf1=self.kf1, Kf2=self.kf2);
        end

        function test_strings(self)
            self.kf2.name = "KF2";
            self.verify_names('First', 'KF2', NameOne="First", Kf2=self.kf2);
        end
    end
end
