# Makierc

English | [中文](README.zh-CN.md)

A ready-made plot style for [Makie](https://docs.makie.org/stable/). Call one function and your figures
get inward ticks on all four sides, dashed grid lines, a serif font and a clean legend. You can
change any part of the style with a keyword.

New to Makie? It is a fast, modern plotting library for Julia, and it is well worth trying. The
same plotting code works with several backends: CairoMakie for publication-quality PDF and SVG
files, GLMakie for fast, interactive 2D and 3D plots on your GPU, and WGLMakie for interactive
plots in the browser. Its layout system makes it easy to line up subplots, legends and colorbars,
and it draws LaTeX labels without a LaTeX installation. The
[Makie documentation](https://docs.makie.org/stable/) is a great place to start.

## Installation

```julia
using Pkg
Pkg.add(url = "https://github.com/zejianzhuang-uv/Makierc.git")
Pkg.add("CairoMakie")
```

Makierc sets the style only. You also need a Makie backend, such as CairoMakie, to draw and save
figures.

## Tutorial

1. [Make your first figure](#1-make-your-first-figure)
2. [Save the figure](#2-save-the-figure)
3. [Change the style](#3-change-the-style)
4. [Use the optional colours and padding](#4-use-the-optional-colours-and-padding)
5. [Choose a font](#5-choose-a-font)
6. [Write math with LaTeX](#6-write-math-with-latex)
7. [Draw a figure with several panels](#7-draw-a-figure-with-several-panels)
8. [Save your style in a config file](#8-save-your-style-in-a-config-file)
9. [Go back to Makie's default style](#9-go-back-to-makies-default-style)

Then see [Common problems](#common-problems) and [All settings](#all-settings).

### 1. Make your first figure

`using Makierc` applies the style, so you can plot right away. Calling `load_makie_config!()` at
the top of a script applies it again; it also shows a reader which style the script uses:

```julia
using CairoMakie, Makierc

load_makie_config!()

x = 0:0.1:2π
fig = Figure()
ax = Axis(fig[1, 1]; xlabel = "x", ylabel = "y", title = "My first figure")
lines!(ax, x, sin.(x); label = "sin(x)")
lines!(ax, x, cos.(x); label = "cos(x)")
axislegend(ax)
fig
```

![The first figure: sine and cosine with inward ticks on all four sides and dashed grid lines](docs/images/first_figure.png)

### 2. Save the figure

Use `savefig` to save it. The file format comes from the file name:

```julia
savefig("first_figure.pdf", fig)
```

The background is transparent by default, which suits slides and web pages. To keep the
background, use `transparent = false`. Other keywords go to Makie's `save`:

```julia
savefig("first_figure.png", fig; transparent = false, px_per_unit = 3)
```

### 3. Change the style

Pass the settings you want to change. Everything else keeps its default value:

```julia
load_makie_config!(lw = 2.5, fontsize = 18, markersize = 10)
```

The new style applies to figures you create after this call, so create the figure again:

```julia
fig = Figure()
ax = Axis(fig[1, 1]; xlabel = "x", ylabel = "y")
lines!(ax, x, sin.(x); label = "sin(x)")
scatter!(ax, 0:6, sin.(0:6); label = "samples")
axislegend(ax)
savefig("custom_style.pdf", fig)
```

Each call starts again from the defaults (and from your config file, if you have one, see
[section 8](#8-save-your-style-in-a-config-file)). Here the second call resets `lw`, so the line
width is back to 1.8:

```julia
load_makie_config!(lw = 2.5)
load_makie_config!(fontsize = 18)
```

To draw figures without grid lines, use `grid = false`. To remove the minor ticks on both axes, use
`minorticks = false`:

```julia
load_makie_config!(grid = false, minorticks = false)
```

A misspelled keyword raises a `MethodError`, so a typo cannot silently do nothing.

### 4. Use the optional colours and padding

Makie's default colours and figure padding are used unless you ask for others. Makierc includes
a 16-colour palette:

```julia
load_makie_config!(palette = Makierc.MPL_PALETTE, figure_padding = 15)
```

You can also pass your own palette:

```julia
load_makie_config!(palette = (color = [:black, :red, :blue], patchcolor = [:gray, :pink, :lightblue]))
```

### 5. Choose a font

The default font is Times New Roman. **It must be installed on your computer**: if it is missing,
Makie picks another font without stopping. To use a different font:

```julia
load_makie_config!(font_regular = "CMU Serif")
```

This sets the regular font only. Text that Makie draws in bold, such as a legend title, still
uses Makie's own bold font.

### 6. Write math with LaTeX

Put an `L` in front of a string to write it as LaTeX. You do not need to install LaTeX:

```julia
using CairoMakie, Makierc

load_makie_config!()

x = range(0, 2π, 200)
fig = Figure()
ax = Axis(fig[1, 1];
    xlabel = L"\sqrt{s}\;[\mathrm{MeV}]",
    ylabel = L"|T(s)|^2",
    title = "A figure with math",
)
lines!(ax, x, sin.(x) .^ 2; label = L"\alpha\,\sin^2\theta")
lines!(ax, x, cos.(x) .^ 2; label = L"\beta\,\cos^2\theta")
axislegend(ax)
fig
```

A figure uses two fonts, and each one has its own keyword:

| Text | Example | Keyword | Default |
|---|---|---|---|
| Normal text and tick labels | `"A figure with math"` | `font_regular` | `"Times New Roman"` |
| LaTeX text | `L"\alpha\,\sin^2\theta"` | `font_latex` | `"STIX"` |

The default, `"STIX"`, looks like matplotlib's `mathtext.fontset: stix`. Its font files come with
Makierc, so you do not need to install them. To use a different font for LaTeX text, pass its name:

```julia
load_makie_config!(font_latex = "NewComputerModern")
```

The names you can use are `"STIX"`, `"NewComputerModern"` (Makie's default), `"TeXGyrePagella"`,
`"TeXGyreHeros"` and `"LucioleMath"`. Call `load_makie_config!` before you create the figure.

To use your own font files, pass a `FontFamily` with their full paths. Any style you leave out
comes from NewComputerModern:

```julia
family = Makie.MathTeXEngine.FontFamily(Dict(
    :regular => "/path/to/MyFont-Regular.otf",
    :italic => "/path/to/MyFont-Italic.otf",
    :bold => "/path/to/MyFont-Bold.otf",
    :bolditalic => "/path/to/MyFont-BoldItalic.otf",
    :math => "/path/to/MyFontMath.otf",
))
load_makie_config!(font_latex = family)
```

The fonts match matplotlib, but the layout comes from Makie, so a figure is not identical. For
example, `\frac` is larger than in matplotlib. In `\sum_{n=0}^{\infty} \int_0^1`, the lower limit of
the integral sits too close to the limit of the sum. To see the two side by side, open
[`test/latex_font.ipynb`](test/latex_font.ipynb).

### 7. Draw a figure with several panels

Put each `Axis` in its own cell of the figure's grid: `fig[1, 1]` is row 1, column 1, and
`fig[1, 2]` is the cell to its right. Here the left panel shows data with error bars and a model,
and the right panel shows the residuals:

```julia
using CairoMakie, Makierc

t = range(0, 4, 200)
tdata = 0.25:0.5:3.75
noise = [0.03, -0.02, 0.04, -0.01, 0.02, -0.03, 0.01, -0.02]
ndata = exp.(-tdata) .+ noise
nerr = fill(0.04, length(tdata))

fig = Figure(size = (900, 380))
ax1 = Axis(fig[1, 1]; xlabel = L"t\;[\mathrm{s}]", ylabel = L"N(t)/N_0", title = "Data and model")
lines!(ax1, t, exp.(-t); label = L"e^{-t}")
errorbars!(ax1, tdata, ndata, nerr)
scatter!(ax1, tdata, ndata; label = "data")
axislegend(ax1)

ax2 = Axis(fig[1, 2]; xlabel = L"t\;[\mathrm{s}]", ylabel = "residual", title = "Residuals")
hlines!(ax2, 0; color = :gray)
errorbars!(ax2, tdata, noise, nerr)
scatter!(ax2, tdata, noise)

savefig("two_panels.pdf", fig)
```

![Two panels: an exponential decay with data points and error bars, and the residuals](docs/images/two_panels.png)

`size = (900, 380)` is the size of the whole figure. The error bars get the same line width as
the lines (`lw`). For more layouts, such as shared axes and colorbars, see Makie's
[layout tutorial](https://docs.makie.org/stable/tutorials/layout-tutorial).

### 8. Save your style in a config file

Like matplotlib's `matplotlibrc`, the file `makierc.toml` keeps your settings, so you do not repeat
them in every script. Write a template with every setting:

```julia
using Makierc
Makierc.create_config()   # ~/.makierc/makierc.toml on macOS, ~/.config/makierc/makierc.toml on Linux
```

Open the file and remove the `# ` in front of each setting you want to change:

```toml
fontsize = 18
grid = false
font_latex = "NewComputerModern"
```

`using Makierc` applies the file, and each `load_makie_config!()` reads it again, so after you edit
the file, call `load_makie_config!()` to see the change. Keywords still win over the file:
`load_makie_config!(fontsize = 12)` uses 12 and takes everything else from the file.

**Where Makierc looks.** As matplotlib does, Makierc uses the first `makierc.toml` it finds:

| Order | Place | matplotlib |
|---|---|---|
| 1 | the current directory, so each project can have its own style | `./matplotlibrc` |
| 2 | `$MAKIERC`: a file, or a directory that holds `makierc.toml` | `$MATPLOTLIBRC` |
| 3 | the config directory: `$MAKIERC_CONFIGDIR` if set, otherwise `~/.makierc` on macOS and `$XDG_CONFIG_HOME/makierc` or `~/.config/makierc` on Linux | `$MPLCONFIGDIR`, `~/.matplotlib`, `~/.config/matplotlib` |
| 4 | none found: the built-in style | built-in `matplotlibrc` |

**Settings in TOML.** Most values look the same as the keywords. These ones are written
differently:

| Setting | In the config file | Example |
|---|---|---|
| `xgridstyle`, `ygridstyle` | dash pattern, or a name | `[0, 3.7, 5.3]`, `"dot"` |
| `xminorticks`, `yminorticks` | number of intervals between major ticks | `5` |
| `legend_backgroundcolor`, `legend_framecolor` | colour, or `[colour, alpha]` | `["white", 0.6]` |
| `figure_padding` | one number, or `[left, right, bottom, top]` | `10` |
| `palette` | list of colours | `["#009AFA", "#F06073"]` |
| `font_latex` | a font name only | `"STIX"` |

**Any other Makie attribute.** Where matplotlib writes `axes.linewidth: 2`, write a section named
after a Makie block or plot type, or a dotted key:

```toml
size = [600, 450]          # a top-level Makie theme entry

[Axis]
spinewidth = 2

[Legend]
framevisible = false

[Lines]
linestyle = ":dash"        # a Julia symbol, :dash
```

`Axis.spinewidth = 2` on one line means the same as the `[Axis]` section. TOML has no Julia
symbols, so write a symbol as a string that starts with a colon: `":dash"` is `:dash`. Other
strings, such as colours (`"red"`) and font names, stay strings. Arrays become tuples, so
`[600, 450]` is `(600, 450)`. Sections are applied after the Makierc settings, so they win.

**Mistakes.** As in matplotlib, a misspelled key, attribute or section, or a value of the wrong
type, gives a warning that names it and the file. Makierc skips it and applies the rest.

**You do not need a `startup.jl`.** Load Makierc together with Makie, and it applies your config
file:

```julia
using CairoMakie, Makierc
```

**Optional: load Makierc by itself.** If you want `using CairoMakie` alone to apply your style, add
these lines to `~/.julia/config/startup.jl`. Skip this if you do not use a `startup.jl`:

```julia
# Makierc: apply your plot style whenever Makie is loaded (CairoMakie, GLMakie, ...)
push!(Base.package_callbacks, function (pkg)
    pkg.name == "Makie" || return
    try
        @eval Main using Makierc
    catch err
        @warn "Makierc could not be loaded" exception = err
    end
end)
```

Now `using CairoMakie` (or GLMakie) also loads Makierc, which applies your config file. Julia still
starts fast, because Makierc is only loaded together with Makie. For this to work, Makierc must be
installed in your default environment (for example `@v1.13`) or in the project you use; otherwise
you get a warning.

### 9. Go back to Makie's default style

```julia
set_theme!()
Makie.MathTeXEngine.set_texfont_family!()  # LaTeX font: set_theme! does not reset it
```

The next `load_makie_config!()` applies your style and your config file again.

## Common problems

**The figure does not have the new style.** A style applies only to figures created after
`load_makie_config!`. Create the figure again after the call.

**`Warning: Could not find font Times New Roman, using TeX Gyre Heros Makie`.** Times New Roman is
not installed on this computer, so Makie uses its own font. Install the font, or choose one you
have: `load_makie_config!(font_regular = "...")`, or `font_regular = "..."` in your config file.

**A warning that starts with `Bad` and names your config file.** A name or a value in
`makierc.toml` is wrong. The warning names the key, the attribute or the value, and the file. Makierc ignores that line and applies the rest.

**Which config file is used?** `Makierc.config_path()` gives the path of the file Makierc reads, or
`nothing` when it finds none.

**`MethodError` from `load_makie_config!`.** A keyword is misspelled. The list of keywords is in
[All settings](#all-settings).

## All settings

These are the keywords of `load_makie_config!`. You can also read this list in the Julia REPL
with `?load_makie_config!`.

| Group | Keyword | Default |
|---|---|---|
| Lines | `lw` (for `Lines`, `Errorbars` and `VLines`) | `1.8` |
| Font | `fontsize` | `16` |
| | `font_regular` | `"Times New Roman"` |
| | `font_latex` | `"STIX"` |
| Markers | `markersize` | `15` |
| Grid | `grid` (`false` turns off every grid) | `true` |
| | `xgridstyle`, `ygridstyle` | `Linestyle([0, 3.7, 5.3])` |
| | `xgridcolor`, `ygridcolor` | `"#b0b0b0"` |
| | `xgridwidth`, `ygridwidth` | `0.8` |
| Tick count | `k_ideal`, `k_min`, `k_max` | `5`, `4`, `10` |
| Ticks | `xtickalign`, `ytickalign` | `1` |
| | `xminortickalign`, `yminortickalign` | `1` |
| | `xticksmirrored`, `yticksmirrored` | `true` |
| | `minorticks` (`false` turns off the minor ticks on both axes) | `true` |
| | `xminorticksvisible`, `yminorticksvisible` | `true` |
| | `xminorticks`, `yminorticks` | `IntervalsBetween(5)` |
| Legend | `legend_backgroundcolor` | `(:white, 0.6)` |
| | `legend_framecolor` | `(:black, 0.3)` |
| | `legend_framewidth` | `1.5` |
| Figure | `figure_padding` | `nothing` (Makie's default) |
| | `palette` | `nothing` (Makie's default) |

The tick count settings apply to both axes. `k_ideal` is the number of ticks to aim for, and
`k_min` and `k_max` are its limits.

## Running the tests

```julia
using Pkg
Pkg.test("Makierc")
```
