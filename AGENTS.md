# AGENTS.md

matspace is a general-purpose MATLAB library: plotting, quaternions, GPS time, statistics, unit
conversions and utilities. Everything ships in one MATLAB package, `+matspace`. There is no build step
for normal use: put the repository root (the folder that contains `+matspace`) on the MATLAB path.

## Layout

| Path | Contents |
| --- | --- |
| `+matspace/+coder` | Versions of built-ins and toolbox functions that MATLAB Coder can compile (`discretize_mex`, `normrnd_mex`, ...). These are plain `.m` files despite the `_mex` suffix. |
| `+matspace/+const` | Constants, each a zero-input function (`matspace.const.DEG2RAD`). |
| `+matspace/+earth` | Latitude, longitude and altitude conversions, and line of sight intersections, on the WGS84 Earth. |
| `+matspace/+enum` | Enumeration classes. |
| `+matspace/+gps` | PRN codes, GPS to UTC/datetime conversion. The leap second table is hard-coded in `get_gps_to_utc_offset.m`. |
| `+matspace/+latex` | LaTeX report and table generation. |
| `+matspace/+paths` | Repository folder lookups (`get_root_dir`, `get_tests_dir`, ...) and path editing. |
| `+matspace/+plotting` | The largest area. `make_*` functions are the lower-level plotters, `plot_*` are mostly the higher-level wrappers, and `Opts.m` holds the shared plot options. |
| `+matspace/+plotting/+colors` | Color maps and color lists. |
| `+matspace/+plotting/+gnds` | Attitude, covariance and state plots. |
| `+matspace/+plotting/+private` | Internal helpers, including the `fun_is_*` input validators. |
| `+matspace/+quaternions`, `+stats`, `+time`, `+units`, `+utils`, `+vectors` | As named. |
| `tests/` | Unit tests (`test_*.m`), plus `run_all_checks.m` and `run_all_doctests.m`. |
| `scripts/` | Example and demo scripts. |
| `mocks/` | Fake `ispc`/`isunix`, which tests put on the path to simulate another OS. |
| `mex/make/` | `make_mex_files.m`; everything else generated under it is git-ignored. |
| `data/` | Random number seeds and the xkcd color list. |
| `docs/Style_Guide/` | LaTeX source of the style guide. |

`+private` is a package, not a MATLAB `private` folder, so its functions must be imported or fully
qualified (`matspace.plotting.private.fun_is_opts`). Treat them as internal anyway.

## Testing

Run from the repository root:

```
matlab -batch "addpath('<repo root>'); assertSuccess(runtests(fullfile(matspace.paths.get_root_dir(), 'tests')))"
```

For one file, use `fullfile(matspace.paths.get_root_dir(), 'tests', 'test_unit.m')`.

- Use absolute paths. A personal `startup.m` (see `startup_template.m`) may change the working folder, in
  which case a bare `runtests` finds zero tests and still looks like a success.
- `tests/run_all_checks.m` runs the MATLAB code analyzer over `+matspace` and errors on any message. It also
  checks all the `.m` files for tabs, trailing whitespace, line breaks at the end of the file, commas without
  a space after them and unsorted imports, and the library for function outputs without brackets.
- `tests/run_all_doctests.m` collects the `Prototype` section of each function into `all_prototypes.m` in
  the current folder, opens it in the editor, then runs it. It needs the MATLAB desktop, and errors under
  `matlab -batch` because there is no editor. Do not commit the generated file. Failing prototypes are reported as warnings, not errors.
- GitHub Actions (`.github/workflows/run_tests.yml`) runs `tests/` on every push with MATLAB R2023b,
  R2024b, R2025b and R2026b. Only R2026b has to pass, and gives the coverage. There is also a GitLab CI configuration.
- Code should work in R2023b, the minimum supported version. Create figures with
  `matspace.plotting.private.new_figure` instead of setting `Theme`, which needs R2025a.

Tests are class-based (`matlab.unittest.TestCase`), one `tests/test_<function>.m` per function. Plotting
tests keep figures hidden (`opts.show_plot = false` or `FigVisible=false`) and close them in teardown.

## Code conventions

- One public function per file, `snake_case`, called by its full package name or through `import`
  statements near the top of the function. Classes are `CamelCase`; constants are `UPPER_CASE`.
- Put a space after each comma (`x(:, i)`), except when joining text within square brackets (`[name,'.',ext]`).
- 4 spaces, no tabs, and lines of about 100 characters (the style guide's limit, not strictly followed).
- `.m` files do not end with a blank line: the last line of code is the end of the file, with no line break
  after it. Many editors and tools add one, so check new and edited files.
- Validate inputs with an `arguments` block. Older code and many plotting functions use `inputParser`
  instead; follow the file you are in.
- Optional settings are name-value arguments in `CamelCase`, passed as `Name=value`
  (`FigVisible=false`), and usually declared as `kwargs.Name` in `arguments` blocks.
- Every `error` and `warning` has an identifier of the form `matspace:<package>:<CamelCase>`, for example
  `matspace:plotting:NoData`. Subpackages use the top one (`plotting`, not `colors`). Only
  `matspace:BadQuat`, which is used across packages, has no package.
- Every public function has a help header in this order. Copy the style of a neighboring file:

```matlab
function [out] = my_func(x)

% MY_FUNC  does something in one line.
%
% Input:
%     x : (1xN) description [units]
%
% Output:
%     out : (1xN) description [units]
%
% Prototype:
%     out = matspace.utils.my_func(1:3);
%     assert(all(out == [1 2 3]));
%
% See Also:
%     matspace.utils.other_func
%
% Change Log:
%     1.  Written by <author> in <Month Year>.
```

`Prototype` must be runnable code, since the doctests execute it. It also has to be followed by a
`See Also`, `Notes`, `References` or `Change Log` section, which is how the doctest parser finds its end.
Add a `Change Log` entry for significant changes.

## Domain conventions

- Quaternions are 4xN with the scalar component last, and `[0; 0; 0; 1]` is the identity.
  `quat_mult` returns a non-negative scalar component. Its argument order is explained in its header.
- Vectors over time are stored with one column per time point (3xN, 4xN). Plotting functions take a
  `DataAsRows` option for the orientation of the data.

## Compiled (mex) code

Files with `%#codegen` on their first line can be compiled with `mex/make/make_mex_files.m`, which
requires MATLAB Coder. The library works without compiling anything. When editing these files:

- Keep to the MATLAB subset that Coder supports.
- Import dependencies with one explicit `import` line each. The build finds dependencies by reading those
  lines, copies the files into a flat folder and strips the imports.
- If you add a function, or change its inputs, update `get_args_ex` in `make_mex_files.m`. Functions not
  listed there are skipped.

## Optional dependencies

- Statistics and Machine Learning Toolbox: used by `get_random_value` unless `use_toolbox=false`.
- Python with matplotlib: used only by `matspace.plotting.colors.get_python_colormap`.
