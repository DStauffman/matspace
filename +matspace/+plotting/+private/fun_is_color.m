function [out] = fun_is_color(x)

% Check whether the input is a single valid color (name, hex code or RGB triplet)
try
    validatecolor(x);
    out = true;
catch
    out = false;
end