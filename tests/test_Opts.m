classdef test_Opts < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the Opts function with the following cases:
    %     Default options
    %     Bad field
    %     Names
    %     Date zero string
    %     Time limits (x2)
    %     Displaying the non-default options

    methods (Test)
        function test_calling(self)
            opts = matspace.plotting.Opts();
            self.verifyTrue(isprop(opts, 'case_name'));
        end

        function test_bad_field(self)
            self.verifyError(@() setfield(matspace.plotting.Opts(), 'new_field_that_does_not_exist', 1), ...
                'MATLAB:noPublicFieldForClass');
        end

        function test_get_names(self)
            opts = matspace.plotting.Opts();
            opts.names = ["Name 1", "Name 2"];
            self.verifyEqual(opts.get_names(1), 'Name 1');
            self.verifyEqual(opts.get_names(3), '');
        end

        function test_get_date_zero_str(self)
            opts = matspace.plotting.Opts();
            self.verifyEqual(opts.get_date_zero_str(), '');
            opts.date_zero = datetime(2019, 4, 1, 18, 0, 0);
            self.verifyEqual(opts.get_date_zero_str(), '  t(0) = 01-Apr-2019 18:00:00 Z');
        end

        function test_get_time_limits(self)
            opts = matspace.plotting.Opts();
            opts.disp_xmin = 60;
            opts.rms_xmax  = [];
            opts.time_base = 'sec';
            opts.time_unit = 'min';
            [d1, d2, r1, r2] = opts.get_time_limits();
            self.verifyEqual(d1, 1);
            self.verifyEqual(d2, inf);
            self.verifyEqual(r1, -inf);
            self.verifyEmpty(r2);
        end

        function test_get_time_limits_dates(self)
            opts = matspace.plotting.Opts().convert_dates('datetime');
            opts.disp_xmin = datetime(2020, 6, 1, 0, 0, 0);
            opts.disp_xmax = datetime(2020, 6, 1, 12, 0, 0);
            [d1, d2, r1, r2] = opts.get_time_limits();
            self.verifyEqual(d1, datetime(2020, 6, 1, 0, 0, 0));
            self.verifyEqual(d2, datetime(2020, 6, 1, 12, 0, 0));
            self.verifyFalse(isfinite(r1));
            self.verifyFalse(isfinite(r2));
        end

        function test_pprint_non_defaults(self)
            opts = matspace.plotting.Opts();
            opts.case_name = 'New';
            opts.save_plot = true;
            opts.use_mean  = true;
            text = evalc('opts.pprint_non_defaults();');
            lines = strip(splitlines(strip(string(text))));
            self.verifyEqual(lines, ["case_name: 'New'"; "save_plot: 1"; "use_mean: 1"]);
        end

        function test_pprint_other_types(self)
            opts = matspace.plotting.Opts();
            [text, non_defaults] = evalc('opts.pprint_non_defaults();');
            self.verifyEmpty(strip(text));
            self.verifyEmpty(non_defaults);
            opts.names     = ["Name 1", "Name 2"];
            opts.colormap  = matspace.plotting.colors.ColorMap([1 0 0]);
            opts.date_zero = datetime(2020, 6, 1);
            opts = opts.convert_dates('datetime');
            [~, non_defaults] = evalc('opts.pprint_non_defaults();');
            self.verifyEqual(sort(fieldnames(non_defaults)), sort({'names'; 'colormap'; 'date_zero'; 'time_base'; ...
                'time_unit'; 'disp_xmin'; 'disp_xmax'; 'rms_xmin'; 'rms_xmax'}));
        end
    end
end