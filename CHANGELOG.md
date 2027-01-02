# Change Log

This covers the important changes. For smaller ones, see the "Change Log" section in the help of each function.

## January 2027 (by David C. Stauffer)

### Changes that may need updates to your code

* Set the minimum supported version to MATLAB R2023b. The tests run on R2023b, R2024b, R2025b and R2026b.
* Renamed the error and warning identifiers to all use `matspace:<package>:<CamelCase>`, such as `matspace:utils:BadOption`. Any code that catches errors or turns off warnings by their old names must be updated, including `matspace:pathsetPackage`, which is now `matspace:paths:PackageFolder`.
* Changed `make_bar_plot` to raise an error when the channels have different times, as it stacked them as if the times matched.

### Other additions and fixes

* Fixed `plot_covariance` and `plot_states` when a filter skips states, where plots were labeled with the wrong state and the last ones were missing. They also now work without `active`, and ignore blank channel names.
* Fixed `make_connected_sets` to join each sighting to its own innovation, instead of to the next sighting, and fixed the `AddQuiver`, `MagRatio` and `ColorMap` options.
* Fixed `plot_position` to label velocities in m/s when they are plotted with positions.
* Fixed `plot_time_history` and `plot_bar_breakdown` to work with dates when the limits in `Opts` are in seconds.
* Wrote the style guide in `docs/Style_Guide`, and applied it to the library.

## December 2026 (by David C. Stauffer)

Much of this came from adding test cases, many based on the `dstauffman` Python library, and then fixing the bugs that they found.

### Changes that may need updates to your code

* Changed the values in `MeasStatus` to 0, 1 and 2 for null, accepted and rejected, to match the documentation. They were 1, 2 and 3.
* Changed `d2dms` and `dms2d` to use the standard convention for negative angles, where the sign applies to the whole angle. Any stored results for negative angles must be converted again.
* Changed `prob_to_rate`, `rate_to_prob` and the annual and monthly probability conversions to raise an error for invalid probabilities or rates.
* Changed `set_random_seed` to use a different seed each time when it isn't repeatable. It always used the same one.

### Corrections that change numerical results

* Corrected the milliarcsecond and microarcsecond unit conversions, which were off by 1e6 and 1e12.
* Corrected `combine_sets` when one of the sets is empty, and its round-off errors.
* Corrected the quaternion magnitude differences from `make_difference_plot`, which also included the Z error.
* Corrected `first_mask` for rows with more than one gap between true values.
* Corrected the RMS in `compare_two_structures` for fields with more than one element.
* Corrected `convert_datetime_to_npdatetime64` and `convert_npdatetime64_to_datetime` for units larger than seconds or smaller than nanoseconds.
* Corrected `betarnd_mex` when both parameters are very small.
* Corrected the CDF in `plot_histogram`, and made it show any data that is outside of the bins.

### Other additions and fixes

* Added the `+earth` package, with `ecf2geod`, `geod2ecf`, `get_earth_shape`, `find_earth_intersect` and `find_earth_intersect_wrapper`.
* Added `quat_from_axis_angle`, `quat_from_rotation_vector`, `convert_att_quat_to_body_rate` and `mustBeQuat`.
* Added `plot_position` and `plot_velocity`.
* Fixed the plotting functions to use all the options that override the ones in `Opts`, such as `SavePlot`, `SavePath`, `CaseName` and `Classify`.
* Fixed the display limits, which were ignored unless they were dates.
* Fixed the `SlideBy` and `SubBy` options in `plot_bar_breakdown`, and single lines in several other plots.
* Fixed `quat_from_euler` to once again allow any number of successive rotations.
* Fixed `pathremove` to keep the folders that were excluded.
* Fixed `load_hdf5` for arrays with more than three dimensions, and for groups without datasets.
* Added formatting checks to `run_all_checks`, and added `AGENTS.md`, which describes the repository.

## January to April 2026 (by David C. Stauffer)

Large refactor of the plotting functions, based on the newer version of the `dstauffman` Python library.

### Changes that may need updates to your code

* Replaced `general_difference_plot`, `general_quaternion_plot` and `plot_error_bars` with `make_difference_plot`, `make_quaternion_plot` and `make_error_bar_plot`.
* Moved the color functions, such as `viridis`, `tab10` and `get_color_lists`, into `+plotting/+colors`.
* Moved `rot` and `drot_matlab` from `+quaternions` to `+vectors`.
* Replaced `gps_to_datevec` with `gps_to_datetime`.
* Removed `nansum`, `nanmean`, `nanrms`, `rms`, `minmin`, `maxmax` and `figmenu`, as current versions of MATLAB can already do them.
* Removed `xextents`, `xscale_plots`, `yscale_plots` and the `MyFigure` class.

### Additions

* Added the `+plotting/+gnds` package, with `plot_attitude`, `plot_covariance` and `plot_states`.
* Added `plot_time_difference`, `make_time_plot`, `make_bar_plot` and `make_categories_plot`.
* Added the `ColorMap` class, and many of the color maps from matplotlib.
* Added conversions for numpy and POSIX dates, and `vec_angle`.

## April 2025 (by David C. Stauffer)

* Added GitHub Actions to run the tests and report the code coverage.

## October 2022 (by David C. Stauffer)

* Added `get_random_value`, for drawing from different distributions without needing any toolboxes.

## April 2020 (by David C. Stauffer)

* Moved everything into the `+matspace` package, so functions must be imported or called by their full names.

## March 2020 (by David C. Stauffer)

* Renamed the library to matspace, and released v1.0.0.

## December 2015 (by David C. Stauffer)

* Original release of the library.
