# 给 Makie 的 issue（中文翻译）

> 这是英文草稿 `makie_issue.md` 的中文翻译，只供你阅读。发到 GitHub 上的是英文版。

**标题：** 提议：恢复用户配置文件（一个类似 matplotlibrc 的 TOML 文件）

## 想法

很多人希望每个脚本都用同一种绘图样式，就像 matplotlib 用户靠 `matplotlibrc` 做到的那样。现在每个脚本开头都得写
`set_theme!(...)` 或 `include("my_theme.jl")`。我提议 Makie 在加载时读取一个可选的 TOML 文件，这样只写
`using CairoMakie` 就能用上自己的样式。

## 历史

Makie（当时叫 AbstractPlotting）以前有这个功能：`__init__` 会 include `~/.config/makie/theme.jl`。2020 年 6 月，它在
JuliaPlots/AbstractPlotting.jl#443 中被删除，原因是在 `__init__` 里调用 `include` 在 Julia 1.5 上会出错。现在
Makie 的 `__init__` 在这个文件存在时仍然会给出警告。

## TOML 文件怎么避开当年的问题

- **不执行代码：** 不用 `include`，这个文件只是数据，用 `TOML` 标准库读取。
- **查找顺序和 matplotlib 一样，用找到的第一个：** 先找 `./makie.toml`，然后是 `$MAKIE_CONFIG`（一个文件或一个目录），
  最后是配置目录（`~/.config/makie`，或 `$XDG_CONFIG_HOME/makie`）。
- **没有文件时什么都不变：** 默认行为和加载时间都和现在一样。
- **配置文件只设定初始主题：** 脚本里的一切设置都优先于它：`set_theme!`、`update_theme!`、`with_theme`，以及画图时直接传的属性。
  `matplotlibrc` 也是这样：它设定默认值，脚本再用 `rcParams` 或关键字参数修改。自己设定了主题的脚本，在哪台电脑上画出来都一样。
  没有设定主题的脚本，会使用运行它的那台电脑上的配置文件，和 matplotlib 一样，这正是配置文件的用途。
- **模板全部注释掉：** 用 `Makie.create_config()` 这样的函数写出一个模板，列出每个设置和它的默认值，全部注释掉，和 `matplotlibrc`
  的模板一样。新文件什么都不改，用户只取消自己想改的那几行的注释。
- **缺字体不会出错：** 电脑上没装的字体，Makie 现在就会给出警告并改用自带字体。所以配置文件里写了另一台电脑没有的字体，也不会导致画不出图。
- **写错时警告并跳过：** 键名写错或值不对时，会给出一条写明文件名的警告，并跳过这一项，和 matplotlib 一样。`[Axis]`
  这类分节里的属性会用 `Makie.attribute_names` 检查。

示例：

```toml
fontsize = 18
size = [600, 450]

[Axis]
spinewidth = 2
xgridvisible = false

[Lines]
linestyle = ":dash"   # TOML 没有符号类型，所以以 ':' 开头的字符串表示 Symbol
```

## 可运行的原型

我在一个小包 Makierc.jl 里实现了这个功能：https://github.com/zejianzhuang-uv/Makierc
（`src/config.jl`，约 200 行，带测试）。它用 `update_theme!` 应用配置文件。

## 想请维护者回答的问题

1. 你们愿意把这个功能并入 Makie，还是更希望它留在单独的包里？
2. TOML 是合适的格式吗？还是你们更希望用别的格式？

如果大家觉得这个想法可以，我可以提交一个 PR。
