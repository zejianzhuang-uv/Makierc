**Title:** Proposal: bring back a user config file (a TOML file like matplotlibrc)

**Body:**

### The idea

Many people want the same plot style in every script, as matplotlib users get from `matplotlibrc`.
Today every script must start with `set_theme!(...)` or `include("my_theme.jl")`. I propose that
Makie reads an optional TOML file when it loads, so `using CairoMakie` alone gives your style.

### History

Makie (then AbstractPlotting) had this: `__init__` included `~/.config/makie/theme.jl`. It was removed
in JuliaPlots/AbstractPlotting.jl#443 (June 2020), because `include` in `__init__` broke on Julia 1.5.
Makie's `__init__` still warns when that file exists.

### How a TOML file avoids the old problem

- No `include`, no code runs: the file is only data, read with the `TOML` stdlib.
- Lookup as in matplotlib, first one found wins: `./makie.toml`, then `$MAKIE_CONFIG` (file or
  directory), then the config directory (`~/.config/makie`, or `$XDG_CONFIG_HOME/makie`).
- No file: nothing changes, so the default behaviour and the load time stay the same.
- The file only sets the starting theme. Everything in a script still wins over it: `set_theme!`,
  `update_theme!`, `with_theme` and the attributes passed to a plot. This is how `matplotlibrc`
  works: it sets the defaults, and a script changes them with `rcParams` or keywords. A script that
  sets its own theme looks the same on every computer. A script that does not set a theme uses the
  config file of the computer it runs on, as with matplotlib. That is the purpose of the file.
- A function such as `Makie.create_config()` writes a template that lists every setting with its
  default, all commented out, as the `matplotlibrc` template does. A new file changes nothing; the
  user uncomments only the lines they want.
- A font that is not installed on a computer already gives a warning, and Makie uses its own font
  instead, so a font in the config file that another computer lacks does not stop plotting.
- A misspelled key or a wrong value gives a warning with the file name and is skipped, as in
  matplotlib. The attributes in a section such as `[Axis]` are checked with `Makie.attribute_names`.

Example:

```toml
fontsize = 18
size = [600, 450]

[Axis]
spinewidth = 2
xgridvisible = false

[Lines]
linestyle = ":dash"   # TOML has no symbols, so a string that starts with ':' is a Symbol
```

### A working prototype

I built this in a small package, Makierc.jl: https://github.com/zejianzhuang-uv/Makierc
(`src/config.jl`, about 200 lines, with tests). It applies the file with `update_theme!`.

### Questions for the maintainers

1. Would you accept this in Makie, or do you prefer it to stay in a separate package?
2. Is TOML the right format, or would you prefer something else?

If the idea is welcome, I can open a PR.
