classdef test_opts_convert_dates < matlab.unittest.TestCase

    % Tests the convert_dates method of the Opts class with the following cases:
    %     Infinite limits, without a date_zero
    %     Finite limits
    %     Other base units
    %     Units already set, but limits not converted
    %     Round trip back to seconds
    %     Already converted (x2)
    %     Missing date_zero
    %     Bad units

    properties
        opts,
        date_zero,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.date_zero = datetime(2020, 6, 1);
            self.opts = matspace.plotting.Opts();
            self.opts.date_zero = self.date_zero;
            self.opts.rms_xmin  = -10;
            self.opts.rms_xmax  = 10;
            self.opts.disp_xmin = 5;
            self.opts.disp_xmax = 150;
        end
    end

    methods
        function verify_dates(self, opts)
            self.verifyEqual(opts.time_base, 'datetime');
            self.verifyEqual(opts.time_unit, 'datetime');
            self.verifyEqual(opts.rms_xmin, datetime(2020, 5, 31, 23, 59, 50));
            self.verifyEqual(opts.rms_xmax, datetime(2020, 6, 1, 0, 0, 10));
            self.verifyEqual(opts.disp_xmin, datetime(2020, 6, 1, 0, 0, 5));
            self.verifyEqual(opts.disp_xmax, datetime(2020, 6, 1, 0, 2, 30));
        end
    end

    methods (Test)
        function test_infinite(self)
            opts = matspace.plotting.Opts().convert_dates('datetime');
            self.verifyEqual(opts.time_base, 'datetime');
            self.verifyEqual(opts.disp_xmin, datetime('-inf'));
            self.verifyEqual(opts.rms_xmax, datetime('inf'));
            opts = opts.convert_dates('sec');
            self.verifyEqual(opts.time_base, 'sec');
            self.verifyEqual(opts.disp_xmin, -inf);
            self.verifyEqual(opts.rms_xmax, inf);
        end

        function test_finite(self)
            self.verify_dates(self.opts.convert_dates('datetime'));
        end

        function test_other_base(self)
            self.opts.time_base = 'min';
            opts = self.opts.convert_dates('datetime');
            self.verifyEqual(opts.rms_xmax, datetime(2020, 6, 1, 0, 10, 0));
        end

        function test_unit_only(self)
            self.opts.time_unit = 'datetime';
            self.verify_dates(self.opts.convert_dates('datetime'));
        end

        function test_round_trip(self)
            opts = self.opts.convert_dates('datetime').convert_dates('sec');
            self.verifyEqual(opts.time_base, 'sec');
            self.verifyEqual(opts.time_unit, 'sec');
            self.verifyEqual([opts.rms_xmin, opts.rms_xmax, opts.disp_xmin, opts.disp_xmax], [-10, 10, 5, 150], ...
                AbsTol=1e-9);
        end

        function test_already_converted(self)
            self.verify_dates(self.opts.convert_dates('datetime').convert_dates('datetime'));
            opts = self.opts.convert_dates('sec');
            self.verifyEqual([opts.rms_xmin, opts.rms_xmax, opts.disp_xmin, opts.disp_xmax], [-10, 10, 5, 150]);
        end

        function test_missing_date_zero(self)
            opts = self.opts.convert_dates('datetime');
            opts.date_zero = [];
            self.verifyError(@() opts.convert_dates('sec'), 'matspace:plotting:MissingDateZero');
            self.opts.date_zero = [];
            self.verifyError(@() self.opts.convert_dates('datetime'), 'matspace:plotting:MissingDateZero');
        end

        function test_bad_units(self)
            self.verifyError(@() self.opts.convert_dates('min'), 'matspace:plotting:BadTimeUnits');
        end
    end
end