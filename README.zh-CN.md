# Makierc

[English](README.md) | 中文

Makierc 为 [Makie](https://docs.makie.org/stable/) 提供一套现成的绘图样式。只需调用一个函数，图就会有四边朝内的刻度、虚线网格、衬线字体和简洁的图例。样式的任何部分都可以用关键字参数修改。

刚接触 Makie？它是 Julia 中快速、现代的绘图库，非常值得一试。同一份绘图代码可以用于多个后端：CairoMakie 用来生成达到出版质量的 PDF 和 SVG 文件，GLMakie 借助 GPU 提供流畅的 2D 和 3D 交互绘图，WGLMakie 则可以在浏览器中交互绘图。它的布局系统让子图、图例和颜色条很容易对齐，而且不需要安装 LaTeX 就能绘制 LaTeX 标签。可以从 [Makie 官方文档](https://docs.makie.org/stable/)开始了解。

## 安装

```julia
using Pkg
Pkg.add(url = "https://github.com/zejianzhuang-uv/Makierc.git")
Pkg.add("CairoMakie")
```

Makierc 只负责设置样式。绘制和保存图形还需要一个 Makie 后端，例如 CairoMakie。

## 教程

1. [画第一张图](#1-画第一张图)
2. [保存图形](#2-保存图形)
3. [修改样式](#3-修改样式)
4. [使用可选的颜色和边距](#4-使用可选的颜色和边距)
5. [选择字体](#5-选择字体)
6. [用 LaTeX 写数学公式](#6-用-latex-写数学公式)
7. [画多个子图](#7-画多个子图)
8. [把样式保存在配置文件中](#8-把样式保存在配置文件中)
9. [恢复 Makie 的默认样式](#9-恢复-makie-的默认样式)

之后可以看[常见问题](#常见问题)和[所有设置](#所有设置)。

### 1. 画第一张图

`using Makierc` 就会应用样式，所以可以直接画图。在脚本开头调用 `load_makie_config!()` 会再应用一次，也能让读脚本的人知道它用的是哪种样式：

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

![第一张图：正弦和余弦曲线，四边刻度朝内，虚线网格](docs/images/first_figure.png)

### 2. 保存图形

用 `savefig` 保存图形，文件格式由文件名决定：

```julia
savefig("first_figure.pdf", fig)
```

背景默认是透明的，适合用于幻灯片和网页。如果要保留背景，请使用 `transparent = false`。其他关键字参数会传给 Makie 的 `save`：

```julia
savefig("first_figure.png", fig; transparent = false, px_per_unit = 3)
```

### 3. 修改样式

传入想修改的设置即可，其余设置保持默认值：

```julia
load_makie_config!(lw = 2.5, fontsize = 18, markersize = 10)
```

新样式只对这次调用之后创建的图形生效，所以需要重新创建图形：

```julia
fig = Figure()
ax = Axis(fig[1, 1]; xlabel = "x", ylabel = "y")
lines!(ax, x, sin.(x); label = "sin(x)")
scatter!(ax, 0:6, sin.(0:6); label = "samples")
axislegend(ax)
savefig("custom_style.pdf", fig)
```

每次调用都会从默认值重新开始（如果你有配置文件，也会重新读取它，见[第 8 节](#8-把样式保存在配置文件中)）。在下面的例子中，第二次调用会重置 `lw`，所以线宽回到 1.8：

```julia
load_makie_config!(lw = 2.5)
load_makie_config!(fontsize = 18)
```

要绘制没有网格线的图形，请使用 `grid = false`。要去掉两个方向的次刻度线，请使用 `minorticks = false`：

```julia
load_makie_config!(grid = false, minorticks = false)
```

关键字拼写错误时会报 `MethodError`，所以拼写错误不会被悄悄忽略。

### 4. 使用可选的颜色和边距

除非另外指定，否则使用 Makie 默认的颜色和图形边距。Makierc 自带一套 16 色调色板：

```julia
load_makie_config!(palette = Makierc.MPL_PALETTE, figure_padding = 15)
```

也可以传入自己的调色板：

```julia
load_makie_config!(palette = (color = [:black, :red, :blue], patchcolor = [:gray, :pink, :lightblue]))
```

### 5. 选择字体

默认字体是 Times New Roman。**电脑上必须装有这个字体**：如果缺少这个字体，Makie 会改用另一种字体，并继续运行。要使用其他字体：

```julia
load_makie_config!(font_regular = "CMU Serif")
```

这里只设置常规字体。Makie 用粗体绘制的文字（例如图例标题）仍然使用 Makie 自带的粗体字体。

### 6. 用 LaTeX 写数学公式

在字符串前加 `L`，就可以按 LaTeX 书写。不需要安装 LaTeX：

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

一张图用到两种字体，分别由各自的关键字参数设置：

| 文字 | 示例 | 关键字 | 默认值 |
|---|---|---|---|
| 普通文字和刻度标签 | `"A figure with math"` | `font_regular` | `"Times New Roman"` |
| LaTeX 文字 | `L"\alpha\,\sin^2\theta"` | `font_latex` | `"STIX"` |

默认值 `"STIX"` 的效果接近 matplotlib 的 `mathtext.fontset: stix`。字体文件已包含在 Makierc 中，不需要另外安装。要给 LaTeX 文字换一种字体，传入字体名称即可：

```julia
load_makie_config!(font_latex = "NewComputerModern")
```

可用的名称有 `"STIX"`、`"NewComputerModern"`（Makie 的默认字体）、`"TeXGyrePagella"`、`"TeXGyreHeros"` 和 `"LucioleMath"`。请在创建图形之前调用 `load_makie_config!`。

要使用自己的字体文件，请传入一个带完整路径的 `FontFamily`。没有指定的字形样式会使用 NewComputerModern：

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

字体与 matplotlib 一致，但排版由 Makie 完成，所以图形不会完全相同。例如，`\frac` 比 matplotlib 中的大；在 `\sum_{n=0}^{\infty} \int_0^1` 中，积分的下限离求和的下限太近。要并排对比，请打开 [`test/latex_font.ipynb`](test/latex_font.ipynb)。

### 7. 画多个子图

把每个 `Axis` 放进图形网格的一个格子里：`fig[1, 1]` 是第 1 行第 1 列，`fig[1, 2]` 是它右边的格子。下面的例子中，左图画带误差棒的数据和模型，右图画残差：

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

![两个子图：带误差棒的指数衰减数据和模型，以及残差](docs/images/two_panels.png)

`size = (900, 380)` 是整张图的大小。误差棒的线宽和曲线相同（`lw`）。共享坐标轴、颜色条等更多布局，见 Makie 的[布局教程](https://docs.makie.org/stable/tutorials/layout-tutorial)。

### 8. 把样式保存在配置文件中

和 matplotlib 的 `matplotlibrc` 一样，文件 `makierc.toml` 可以保存你的设置，这样就不用在每个脚本里重复写。先生成一个列出全部设置的模板：

```julia
using Makierc
Makierc.create_config()   # macOS 上写入 ~/.makierc/makierc.toml，Linux 上写入 ~/.config/makierc/makierc.toml
```

打开这个文件，把想修改的设置前面的 `# ` 删掉：

```toml
fontsize = 18
grid = false
font_latex = "NewComputerModern"
```

`using Makierc` 会应用这个文件，每次调用 `load_makie_config!()` 也会重新读取它。所以修改文件之后，调用一次 `load_makie_config!()` 就能看到变化。关键字参数仍然优先于配置文件：`load_makie_config!(fontsize = 12)` 使用 12，其余设置取自配置文件。

**Makierc 在哪里找配置文件。** 和 matplotlib 一样，Makierc 使用找到的第一个 `makierc.toml`：

| 顺序 | 位置 | matplotlib |
|---|---|---|
| 1 | 当前目录，所以每个项目可以有自己的样式 | `./matplotlibrc` |
| 2 | `$MAKIERC`：一个文件，或包含 `makierc.toml` 的目录 | `$MATPLOTLIBRC` |
| 3 | 配置目录：如果设置了 `$MAKIERC_CONFIGDIR` 就用它；否则 macOS 上是 `~/.makierc`，Linux 上是 `$XDG_CONFIG_HOME/makierc` 或 `~/.config/makierc` | `$MPLCONFIGDIR`、`~/.matplotlib`、`~/.config/matplotlib` |
| 4 | 都没找到：使用内置样式 | 内置的 `matplotlibrc` |

**TOML 中的写法。** 大多数设置的写法和关键字参数相同。下面这些写法不同：

| 设置 | 在配置文件中的写法 | 示例 |
|---|---|---|
| `xgridstyle`、`ygridstyle` | 虚线模式或名称 | `[0, 3.7, 5.3]`、`"dot"` |
| `xminorticks`、`yminorticks` | 两个主刻度之间的间隔数 | `5` |
| `legend_backgroundcolor`、`legend_framecolor` | 颜色，或 `[颜色, 透明度]` | `["white", 0.6]` |
| `figure_padding` | 一个数，或 `[左, 右, 下, 上]` | `10` |
| `palette` | 颜色列表 | `["#009AFA", "#F06073"]` |
| `font_latex` | 只能写字体名称 | `"STIX"` |

**其他任意 Makie 属性。** matplotlib 写成 `axes.linewidth: 2` 的地方，这里写一个以 Makie 组件或绘图类型命名的分节，或者用带点的键：

```toml
size = [600, 450]          # Makie 顶层主题属性

[Axis]
spinewidth = 2

[Legend]
framevisible = false

[Lines]
linestyle = ":dash"        # Julia 符号 :dash
```

一行写 `Axis.spinewidth = 2` 和 `[Axis]` 分节的效果相同。TOML 没有 Julia 的符号类型，所以符号要写成以冒号开头的字符串：`":dash"` 就是 `:dash`。其他字符串，例如颜色（`"red"`）和字体名称，仍然是字符串。数组会变成元组，所以 `[600, 450]` 就是 `(600, 450)`。分节在 Makierc 设置之后应用，所以分节优先。

**写错时。** 和 matplotlib 一样，键名、属性名或分节名拼错，或者值的类型不对，都会显示一条警告，写明是哪一项、哪个文件。Makierc 会跳过这一项，照常应用其余设置。

**不需要 `startup.jl`。** 把 Makierc 和 Makie 一起加载，它就会应用你的配置文件：

```julia
using CairoMakie, Makierc
```

**可选：自动加载 Makierc。** 如果希望只写 `using CairoMakie` 也能应用样式，可以把下面几行加到 `~/.julia/config/startup.jl`。不用 `startup.jl` 的话，跳过这一步即可：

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

这样 `using CairoMakie`（或 GLMakie）时也会加载 Makierc，并应用你的配置文件。Julia 的启动速度不受影响，因为 Makierc 只会和 Makie 一起加载。要让它生效，Makierc 必须安装在默认环境（例如 `@v1.13`）或你正在使用的项目中，否则会显示警告。

### 9. 恢复 Makie 的默认样式

```julia
set_theme!()
Makie.MathTeXEngine.set_texfont_family!()  # LaTeX 字体：set_theme! 不会重置它
```

下次调用 `load_makie_config!()` 时，会重新应用你的样式和配置文件。

## 常见问题

**图没有用上新样式。** 样式只对调用 `load_makie_config!` 之后创建的图形生效。调用之后重新创建图形即可。

**`Warning: Could not find font Times New Roman, using TeX Gyre Heros Makie`。** 这台电脑没有安装 Times New Roman，所以 Makie 改用了自带的字体。安装这个字体，或者换一个已安装的字体：`load_makie_config!(font_regular = "...")`，或者在配置文件里写 `font_regular = "..."`。

**出现以 `Bad` 开头、写着你的配置文件路径的警告。** `makierc.toml` 里有一项的名称或值写错了。警告会写明是哪个键、属性或值，以及哪个文件。Makierc 会忽略这一行，照常应用其余设置。

**用的是哪个配置文件？** `Makierc.config_path()` 返回 Makierc 读取的文件路径；没有找到时返回 `nothing`。

**`load_makie_config!` 报 `MethodError`。** 关键字拼错了。关键字列表见[所有设置](#所有设置)。

## 所有设置

下表列出 `load_makie_config!` 的全部关键字参数。也可以在 Julia REPL 中输入 `?load_makie_config!` 查看。

| 类别 | 关键字 | 默认值 |
|---|---|---|
| 线条 | `lw`（用于 `Lines`、`Errorbars` 和 `VLines`） | `1.8` |
| 字体 | `fontsize` | `16` |
| | `font_regular` | `"Times New Roman"` |
| | `font_latex` | `"STIX"` |
| 标记 | `markersize` | `15` |
| 网格 | `grid`（`false` 表示关闭所有网格） | `true` |
| | `xgridstyle`、`ygridstyle` | `Linestyle([0, 3.7, 5.3])` |
| | `xgridcolor`、`ygridcolor` | `"#b0b0b0"` |
| | `xgridwidth`、`ygridwidth` | `0.8` |
| 刻度数量 | `k_ideal`、`k_min`、`k_max` | `5`、`4`、`10` |
| 刻度 | `xtickalign`、`ytickalign` | `1` |
| | `xminortickalign`、`yminortickalign` | `1` |
| | `xticksmirrored`、`yticksmirrored` | `true` |
| | `minorticks`（`false` 表示关闭两个方向的次刻度线） | `true` |
| | `xminorticksvisible`、`yminorticksvisible` | `true` |
| | `xminorticks`、`yminorticks` | `IntervalsBetween(5)` |
| 图例 | `legend_backgroundcolor` | `(:white, 0.6)` |
| | `legend_framecolor` | `(:black, 0.3)` |
| | `legend_framewidth` | `1.5` |
| 图形 | `figure_padding` | `nothing`（Makie 默认值） |
| | `palette` | `nothing`（Makie 默认值） |

刻度数量设置同时作用于两个坐标轴。`k_ideal` 是期望的刻度数量，`k_min` 和 `k_max` 是它的下限和上限。

## 运行测试

```julia
using Pkg
Pkg.test("Makierc")
```
