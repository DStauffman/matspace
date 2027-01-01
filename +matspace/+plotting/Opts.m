classdef Opts

    % OPTS  defines the class for all the possible plotting options.
    %
    % Input:
    %     overrides : (struct) existing Opts instance or similar struct to use to override the defaults
    %
    % Output:
    %     Opts ......... : (class) plotting options
    %         .case_name : (row) string specifying the name of the case to be plotted [char]
    %         .date_zero : (1x6) datevec (or datetime) of t = 0 time [year month day hour minute second]
    %         .save_plot : (scalar) true/false flag for whether to save the plots [bool]
    %         .save_path : (row) string specifying the location for the plots to be saved [char]
    %         .show_plot : (scalar) true/false flag to show the plots or only save to disk [bool]
    %         .show_link : (scalar) true/false flag to show a link to the folder where the plots were saved [bool]
    %         .plot_type : (row) string specifying the type of plot to save to disk, from {'png','jpg','fig','emf'} [char]
    %         .sub_plots : (scalar) true/false flag specifying whether to plot as subplots or separate figures [bool]
    %         .sing_line : (scalar) true/false flag specifying to only plot one line per axes, using subplots as necessary [bool]
    %         .plot_locs : (row) string specifying plot location, from: {'full','fullscreen','huge','left','right','top','bottom','tile'} [char]
    %         .disp_xmin : (scalar) minimum time to display on plot [sec]
    %         .disp_xmax : (scalar) maximum time to display on plot [sec]
    %         .rms_xmin  : (scalar) minimum time from which to begin RMS calculations [sec]
    %         .rms_xmax  : (scalar) maximum time from which to end RMS calculations [sec]
    %         .show_rms  : (scalar) true/false flag for whether to show the RMS in the legend [bool]
    %         .use_mean  : (scalar) true/false flag for using mean instead of RMS for legend calculations [bool]
    %         .lab_vert  : (scalar) true/false flag for whether to label the RMS/Mean line in the legend [bool]
    %         .show_zero : (scalar) true/false flag for whether to show Y=0 on the plot axis [bool]
    %         .quat_comp : (scalar) true/false flag to plot quaternion component differences or just the angle [bool]
    %         .show_xtra : (scalar) true/false flag to show extra points in one vector or the other when plotting differences [bool]
    %         .time_base : (row) string specifying the base units of time, typically from {'sec', 'months'} [char]
    %         .time_unit : (row) string specifying the time unit for the x axis, from {'', 'sec', 'min', 'hr', 'day', 'month', 'year'} [char]
    %         .colormap  : (row) string specifying the name of the colormap to use [char]
    %         .leg_spot  : (row) string specifying the location of the legend, from {'north', 'south', 'east', 'west',
    %             'northeast', 'northwest', 'southeast', 'southwest', 'northoutside', 'southoutside', 'eastoutside',
    %             'westoutside', 'northeastoutside', 'northwestoutside', 'southeastoutside', 'southwestoutside',
    %             'best', 'bestoutside'} [char]
    %         .classify  : (row) string specifying the classification level to put on plots [char]
    %         .names     : (1xN) of (string) specifying the name of the data structures to be plotted [char]
    %
    % Prototype:
    %     opts = matspace.plotting.Opts();
    %
    % Change Log:
    %     1.  Written by David C. Stauffer in September 2013.
    %     2.  Added to matspace library in December 2015.
    %     3.  Updated by David C. Stauffer in January 2018 to use string array for names.
    %     4.  Updated by David C. Stauffer in April 2020 to put into a package.
    %     5.  Updated in December 2026 to use the names from the arguments and structures.
    %     6.  Updated in December 2026 to convert dates back to seconds and handle other base units.
    %     7.  Updated by David C. Stauffer in January 2027 to use the standard error identifiers.

    properties
        case_name,
        date_zero,
        save_plot,
        save_path,
        show_plot,
        show_link,
        plot_type,
        sub_plots,
        sing_line,
        plot_locs,
        disp_xmin,
        disp_xmax,
        rms_xmin,
        rms_xmax,
        show_rms,
        use_mean,
        lab_vert,
        show_zero,
        quat_comp,
        show_xtra,
        time_base,
        time_unit,
        colormap,
        leg_spot,
        classify,
        names,
    end

    methods
        function self = Opts(overrides)
            % imports
            import matspace.plotting.colors.ColorMap
            % check optional inputs
            switch nargin
                case 0
                    overrides = struct();
                case 1
                    % if already a class instance, then just pass it through unmodified
                    if isa(overrides, 'matspace.plotting.Opts')
                        self = overrides;
                        return
                    elseif isstruct(overrides) || isempty(overrides)
                        % nop
                    else
                        error('matspace:plotting:BadType', 'Unexpected input type.');
                    end
                otherwise
                    error('matspace:UnexpectedNargin', 'Unexpected number of inputs: "%i"', nargin);
            end
            % build new output class with defaults
            self.case_name = '';
            self.date_zero = [];
            self.save_plot = false;
            self.save_path = pwd;
            self.show_plot = true;
            self.show_link = false;
            self.plot_type = 'png';
            self.sub_plots = true;
            self.sing_line = false;
            self.plot_locs = 'default';
            self.disp_xmin = -inf;
            self.disp_xmax = inf;
            self.rms_xmin  = -inf;
            self.rms_xmax  = inf;
            self.show_rms  = true;
            self.use_mean  = false;
            self.lab_vert  = true;
            self.show_zero = false;
            self.quat_comp = false;
            self.show_xtra = true;
            self.time_base = 'sec'; % Nominally seconds or years, time when no scaling done
            self.time_unit = ''; % Time unit to display plots in, potentially scaling from the base
            self.colormap  = ColorMap();
            self.leg_spot  = 'best';
            self.classify  = '';
            self.names     = "";

            % get the fields from the overrides and store them to self
            if ~isempty(overrides)
                fields = fieldnames(overrides);
                for i = 1:length(fields)
                    self.(fields{i}) = overrides.(fields{i});
                end
            end
        end

        function [name] = get_names(self, ix)
            % Get the specified name from the list.
            if length(self.names) >= ix
                name = self.names{ix};
            else
                name = '';
            end
        end

        function [name_one, name_two] = get_name_one_and_two(self, kwargs)
            % Get the first and second names from kwargs, or class names, or this opts structure.
            arguments
                self
                kwargs.NameOne {mustBeTextScalar} = ''
                kwargs.NameTwo {mustBeTextScalar} = ''
                kwargs.Kf1 {mustBeStructOrEmpty} = []
                kwargs.Kf2 {mustBeStructOrEmpty} = []
            end
            name_one = self.pick_name(kwargs.NameOne, kwargs.Kf1, 1);
            name_two = self.pick_name(kwargs.NameTwo, kwargs.Kf2, 2);
        end

        function [name] = pick_name(self, name, kf, ix)
            % Use the given name if there is one, then the name of the structure, then this opts structure.
            if strlength(name) == 0
                if isfield(kf, 'name') && ~isempty(kf.name) && strlength(kf.name) > 0
                    name = kf.name;
                else
                    name = self.get_names(ix);
                end
            end
            name = char(name);
        end

        function [start_date] = get_date_zero_str(self, date)
            % Gets a string representation of date_zero, typically used to print on an X axis.
            %
            % Input:
            %     date : |opt| (scalar) date to use instead of date_zero [datetime or datevec]
            %
            % Output:
            %     start_date : (row) text for the date of time zero, empty if there isn't one [char]
            %
            % Prototype:
            %     opts = matspace.plotting.Opts();
            %     opts.date_zero = datetime(2019, 4, 1, 18, 0, 0);
            %     assert(strcmp(opts.get_date_zero_str(), '  t(0) = 01-Apr-2019 18:00:00 Z'));
            TIMESTR_FORMAT = 'dd-MMM-uuuu HH:mm:ss';
            if nargin == 1 || isempty(date)
                if isempty(self.date_zero) || isnat(self.date_zero)
                    start_date = '';
                else
                    start_date = ['  t(0) = ',char(self.date_zero, TIMESTR_FORMAT),' Z'];
                end
            elseif isa(date, 'datetime')
                start_date = ['  t(0) = ',char(date, TIMESTR_FORMAT),' Z'];
            else
                temp_date = datetime(date);
                start_date = ['  t(0) = ',char(temp_date, TIMESTR_FORMAT),' Z'];
            end
        end

        function [disp_xmin, disp_xmax, rms_xmin, rms_xmax] = get_time_limits(self)
            % Returns the display and RMS limits in the current time units.

            import matspace.plotting.convert_time_units

            function [new_value] = convert(value)
                if ~isempty(value) && isfinite(value)
                    new_value = convert_time_units(value, self.time_base, self.time_unit);
                else
                    new_value = value;
                end
            end

            if strcmp(self.time_base, 'datetime')
                disp_xmin = self.disp_xmin;
                disp_xmax = self.disp_xmax;
                rms_xmin  = self.rms_xmin;
                rms_xmax  = self.rms_xmax;
                return
            end

            disp_xmin = convert(self.disp_xmin);
            disp_xmax = convert(self.disp_xmax);
            rms_xmin  = convert(self.rms_xmin);
            rms_xmax  = convert(self.rms_xmax);
        end

        function [self] = convert_dates(self, time_units)
            % Convert the time limits to dates ('datetime') or back to seconds from date_zero ('sec').
            %
            % Note: this is a value class, so the output must be saved: opts = opts.convert_dates('datetime');
            import matspace.plotting.convert_time_to_date
            limits = ["disp_xmin", "disp_xmax", "rms_xmin", "rms_xmax"];
            is_date = strcmp(self.time_base, 'datetime');
            switch time_units
                case 'datetime'
                    % any limits that are still numeric are in the original base units
                    old_units = self.time_base;
                    if is_date
                        old_units = 'sec';
                    end
                    for field = limits
                        self.(field) = convert_time_to_date(self.(field), self.date_zero, old_units);
                    end
                    self.time_base = 'datetime';
                case 'sec'
                    for field = limits
                        self.(field) = self.convert_date_to_sec(self.(field));
                    end
                    % if not using dates, then the numeric limits are still in the original base units
                    if is_date
                        self.time_base = 'sec';
                    end
                otherwise
                    error('matspace:plotting:BadTimeUnits', 'Unexpected units of "%s".', time_units);
            end
            self.time_unit = time_units;
        end

        function [time] = convert_date_to_sec(self, date)
            % Convert a single date to seconds from date_zero, leaving any numeric values alone.
            if ~isdatetime(date)
                time = date;
            elseif isnat(date)
                time = nan;
            elseif isinf(date)
                time = inf;
                if date < datetime(2000, 1, 1, TimeZone=date.TimeZone)
                    time = -inf;
                end
            elseif isempty(self.date_zero)
                error('matspace:plotting:MissingDateZero', 'There is no date_zero to use to convert from datetime objects.');
            else
                time = seconds(date - datetime(self.date_zero));
            end
        end

        function [non_defaults] = pprint_non_defaults(self)
            % Displays only the non-default values within the structure

            % Imports
            import matspace.plotting.Opts
            % create default for comparison
            Nom = Opts();
            % get the fields to compare
            fields = fieldnames(Nom);
            % initialize a structure to hold the non-defaults
            non_defaults = [];
            % loop through the fields
            for i = 1:length(fields)
                % alias this field
                this_field = fields{i};
                % determine how to compare
                if ischar(Nom.(this_field))
                    % if text, do a string comparison
                    if ~strcmp(self.(this_field), Nom.(this_field))
                        non_defaults.(this_field) = self.(this_field);
                    end
                else
                    % otherwise, compare the values, which can be any size or type
                    if ~isequaln(self.(this_field), Nom.(this_field))
                        non_defaults.(this_field) = self.(this_field);
                    end
                end
            end
            % display the resulting structure using built-in matlab options
            disp(non_defaults);
        end
    end
end


%% Custom validator functions
function mustBeStructOrEmpty(x)
    if ~isempty(x) && ~isstruct(x)
        throwAsCaller(MException('matspace:plotting:BadKf','Input must be empty or a GND structure.'))
    end
end