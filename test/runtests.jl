using Test

# Keep the tests away from the user's own config file: `using Makierc` reads it. The current
# directory, `MAKIERC` and the config directory are all searched, so point them at empty places.
const NO_CONFIG = joinpath(mktempdir(), "missing.toml")
ENV["MAKIERC"] = NO_CONFIG
ENV["MAKIERC_CONFIGDIR"] = mktempdir()
cd(mktempdir())

using Makie
using Makierc
using Makie.LaTeXStrings

current(block, key) = to_value(Makie.current_default_theme()[block][key])
current(key) = to_value(Makie.current_default_theme()[key])

@testset "load_makie_config!" begin
    @testset "defaults are the package style" begin
        load_makie_config!()
        @test current(:fontsize) == 16
        @test to_value(current(:fonts).regular) == "Times New Roman"
        @test current(:Lines, :linewidth) == 1.8
        @test current(:Scatter, :markersize) == 15
        @test current(:Axis, :xtickalign) == 1
        @test current(:Legend, :framewidth) == 1.5
    end

    @testset "keywords override the matching setting" begin
        load_makie_config!(lw = 2.5, fontsize = 20, markersize = 8)
        @test current(:Lines, :linewidth) == 2.5
        @test current(:Errorbars, :linewidth) == 2.5
        @test current(:VLines, :linewidth) == 2.5
        @test current(:fontsize) == 20
        @test current(:Scatter, :markersize) == 8
    end

    @testset "an override keeps the other settings" begin
        load_makie_config!(fontsize = 20)
        @test current(:Lines, :linewidth) == 1.8
        @test current(:Axis, :xticksmirrored) == true
    end

    @testset "a new call does not remember the previous one" begin
        load_makie_config!(lw = 2.5)
        load_makie_config!()
        @test current(:Lines, :linewidth) == 1.8
    end

    @testset "k_ideal sets the tick target" begin
        load_makie_config!(k_ideal = 7)
        @test current(:Axis, :xticks).k_ideal == 7
        @test current(:Axis, :yticks).k_ideal == 7
    end

    @testset "palette and figure_padding are opt-in" begin
        load_makie_config!(figure_padding = 30, palette = Makierc.MPL_PALETTE)
        @test current(:figure_padding) == 30
        @test to_value(current(:palette)[:color]) == Makierc.MPL_PALETTE.color
    end

    @testset "font_latex sets the font of LaTeX text" begin
        MTE = Makie.MathTeXEngine
        chars(str) = [e[1] for e in MTE.generate_tex_elements(str) if e[1] isa MTE.TeXChar]
        font_of(str) = only(unique((c.font.family_name, c.font.style_name) for c in chars(str)))

        @testset "the default looks like matplotlib's mathtext.fontset = stix" begin
            load_makie_config!()
            @test font_of(L"\mathrm{a}1") == ("STIXGeneral", "Regular")
            @test font_of(L"x") == ("STIXGeneral", "Italic")
            @test font_of(L"\alpha\pi\epsilon") == ("STIXGeneral", "Italic")
            @test font_of(L"\mathbf{P}") == ("STIXGeneral", "Bold")
        end

        @testset "common math symbols have a glyph" begin
            load_makie_config!()
            str = L"\alpha\omega\hbar\Lambda\Sigma\sum\int\sqrt{x}\frac{a}{b}\leq\geq\infty\pm\times\to\partial\nabla\ell"
            @test all(c -> c.glyph_id != 0, chars(str))
        end

        @testset "a built-in family can be chosen by name" begin
            load_makie_config!(font_latex = "TeXGyrePagella")
            @test font_of(L"\mathrm{a}") == ("TeX Gyre Pagella", "Regular")
        end

        @testset "a custom FontFamily can be passed" begin
            load_makie_config!(font_latex = MTE.FontFamily("TeXGyreHeros"))
            @test font_of(L"\mathrm{a}") == ("TeX Gyre Heros Makie", "Regular")
        end

        @testset "a new call does not remember the previous font" begin
            load_makie_config!(font_latex = "TeXGyrePagella")
            load_makie_config!()
            @test font_of(L"\mathrm{a}") == ("STIXGeneral", "Regular")
        end

        @testset "an unknown name raises an error and keeps the font" begin
            load_makie_config!()
            @test_throws ArgumentError load_makie_config!(font_latex = "NoSuchFont")
            @test font_of(L"\mathrm{a}") == ("STIXGeneral", "Regular")
        end
    end

    @testset "grid" begin
        function grid_flags()
            fig = Figure()
            ax = Axis(fig[1, 1])
            ax3 = Axis3(fig[1, 2])
            polar = PolarAxis(fig[1, 3])
            return (
                ax.xgridvisible[], ax.ygridvisible[], ax.xminorgridvisible[], ax.yminorgridvisible[],
                ax3.xgridvisible[], ax3.ygridvisible[], ax3.zgridvisible[],
                polar.rgridvisible[], polar.thetagridvisible[],
                polar.rminorgridvisible[], polar.thetaminorgridvisible[],
            )
        end

        @testset "grid = false turns off every grid" begin
            load_makie_config!(grid = false)
            @test !any(grid_flags())
        end

        @testset "the default keeps the major grids on" begin
            load_makie_config!()
            @test grid_flags() == (
                true, true, false, false,
                true, true, true,
                true, true, false, false,
            )
        end

        @testset "a new call turns the grid on again" begin
            load_makie_config!(grid = false)
            load_makie_config!()
            fig = Figure()
            @test Axis(fig[1, 1]).xgridvisible[] == true
        end
    end

    @testset "minorticks" begin
        function minor_flags()
            ax = Axis(Figure()[1, 1])
            return (ax.xminorticksvisible[], ax.yminorticksvisible[])
        end

        @testset "minorticks = false turns off the minor ticks on both axes" begin
            load_makie_config!(minorticks = false)
            @test minor_flags() == (false, false)
        end

        @testset "minorticks = false wins over the per-axis keywords" begin
            load_makie_config!(minorticks = false, xminorticksvisible = true)
            @test minor_flags() == (false, false)
        end

        @testset "the default keeps the minor ticks on" begin
            load_makie_config!()
            @test minor_flags() == (true, true)
        end

        @testset "a per-axis keyword still works on its own" begin
            load_makie_config!(xminorticksvisible = false)
            @test minor_flags() == (false, true)
        end

        @testset "major ticks stay on" begin
            load_makie_config!(minorticks = false)
            ax = Axis(Figure()[1, 1])
            @test ax.xticksvisible[] == true
            @test ax.yticksvisible[] == true
        end
    end

    @testset "config file" begin
        function with_config(f, text)
            path = joinpath(mktempdir(), "makierc.toml")
            write(path, text)
            withenv(f, "MAKIERC" => path)
        end
        load_with(text; kwargs...) = with_config(() -> load_makie_config!(; kwargs...), text)

        @testset "no config file gives the built-in defaults" begin
            withenv("MAKIERC" => NO_CONFIG) do
                load_makie_config!()
            end
            @test current(:fontsize) == 16
            @test current(:Axis, :xgridvisible) == true
        end

        @testset "settings in the file are applied" begin
            load_with("""
                fontsize = 20
                lw = 2.5
                grid = false
                font_latex = "NewComputerModern"
                xgridstyle = [0, 2, 2]
                xminorticks = 4
                legend_backgroundcolor = ["white", 0.5]
                figure_padding = [1, 2, 3, 4]
                palette = ["red", "blue"]
                """)
            @test current(:fontsize) == 20
            @test current(:Lines, :linewidth) == 2.5
            @test current(:Axis, :xgridvisible) == false
            @test Makie.MathTeXEngine.get_texfont_family() ==
                  Makie.MathTeXEngine.FontFamily("NewComputerModern")
            @test current(:Axis, :xgridstyle).value == [0, 2, 2]
            @test current(:Axis, :xminorticks) == IntervalsBetween(4)
            @test Makie.to_color(current(:Legend, :backgroundcolor)) == Makie.RGBAf(1, 1, 1, 0.5)
            @test current(:figure_padding) == (1, 2, 3, 4)
            @test to_value(current(:palette)[:color]) == Makie.to_color.(["red", "blue"])
        end

        @testset "keywords override the file" begin
            load_with("fontsize = 20\nlw = 2.5\n"; fontsize = 12)
            @test current(:fontsize) == 12
            @test current(:Lines, :linewidth) == 2.5
        end

        @testset "a bad key is skipped with a warning that names it and the file" begin
            @test_logs (:warn, r"fontsiz.*makierc\.toml"s) load_with("fontsiz = 20\nlw = 2.5\n")
            @test current(:Lines, :linewidth) == 2.5    # the other settings still apply
        end

        @testset "a bad value is skipped with a warning" begin
            @test_logs (:warn, r"xminorticks") load_with("xminorticks = \"five\"\n")
            @test current(:Axis, :xminorticks) == IntervalsBetween(5)
        end

        @testset "sections set any Makie attribute" begin
            load_with("""
                lw = 2.5
                size = [700, 500]
                [Axis]
                spinewidth = 3
                [Legend]
                padding = [1, 2, 3, 4]
                [Lines]
                linewidth = 4
                """)
            @test Axis(Figure()[1, 1]).spinewidth[] == 3
            @test current(:Axis, :xtickalign) == 1      # the rest of the Makierc style stays
            @test current(:Legend, :padding) == (1, 2, 3, 4)
            @test current(:size) == (700, 500)
            @test current(:Lines, :linewidth) == 4      # a section wins over a flat setting
        end

        @testset "a string starting with a colon is a Julia symbol" begin
            load_with("""
                [Lines]
                linestyle = ":dash"
                [Scatter]
                marker = ":rect"
                color = "red"
                """)
            @test current(:Lines, :linestyle) === :dash
            @test current(:Scatter, :marker) === :rect
            @test current(:Scatter, :color) == "red"    # other strings stay strings
        end

        @testset "dotted keys work like sections" begin
            load_with("Axis.spinewidth = 5\n")
            @test Axis(Figure()[1, 1]).spinewidth[] == 5
        end

        @testset "a bad attribute or section is skipped with a warning" begin
            @test_logs (:warn, r"spinewidht") load_with("[Axis]\nspinewidht = 3\n")
            @test_logs (:warn, r"Axsi") load_with("[Axsi]\nspinewidth = 3\n")
        end

        @testset "the search order follows matplotlib" begin
            dir_file(dir, size) = (write(joinpath(dir, "makierc.toml"), "fontsize = $size\n"); dir)
            cwd = dir_file(mktempdir(), 23)
            envdir = dir_file(mktempdir(), 24)
            configdir = dir_file(mktempdir(), 25)
            fontsize_with(env...) = (withenv(load_makie_config!, env...); current(:fontsize))

            # 1. makierc.toml in the current directory
            @test cd(() -> fontsize_with("MAKIERC" => envdir, "MAKIERC_CONFIGDIR" => configdir), cwd) == 23
            # 2. MAKIERC, a file or a directory
            @test fontsize_with("MAKIERC" => joinpath(envdir, "makierc.toml"), "MAKIERC_CONFIGDIR" => configdir) == 24
            @test fontsize_with("MAKIERC" => envdir, "MAKIERC_CONFIGDIR" => configdir) == 24
            # 3. the config directory
            @test fontsize_with("MAKIERC" => nothing, "MAKIERC_CONFIGDIR" => configdir) == 25
            # 4. nothing found: built-in defaults
            @test fontsize_with("MAKIERC" => nothing, "MAKIERC_CONFIGDIR" => mktempdir()) == 16
        end

        @testset "the config directory follows matplotlib" begin
            withenv("MAKIERC_CONFIGDIR" => nothing, "XDG_CONFIG_HOME" => "/xdg") do
                expected = Sys.islinux() ? joinpath("/xdg", "makierc") : joinpath(homedir(), ".makierc")
                @test Makierc.config_dir() == expected
            end
            withenv("MAKIERC_CONFIGDIR" => "/mine") do
                @test Makierc.config_dir() == "/mine"
            end
        end

        @testset "using Makierc applies the config file" begin
            path = joinpath(mktempdir(), "makierc.toml")
            write(path, "fontsize = 21\n")
            code = """
                using Makie, Makierc
                print(to_value(Makie.current_default_theme()[:fontsize]))
                """
            cmd = `$(Base.julia_cmd()) --startup-file=no -e $code`
            cmd = addenv(cmd, "MAKIERC" => path, "JULIA_LOAD_PATH" => join(Base.load_path(), Sys.iswindows() ? ";" : ":"))
            @test readchomp(cmd) == "21"
        end

        @testset "the startup.jl hook applies the config file when Makie loads" begin
            path = joinpath(mktempdir(), "makierc.toml")
            write(path, "fontsize = 22\n")
            hook = read(joinpath(pkgdir(Makierc), "test", "startup_hook.jl"), String)
            code = hook * """
                println(isdefined(Main, :Makierc))
                using Makie
                print(to_value(Makie.current_default_theme()[:fontsize]))
                """
            cmd = `$(Base.julia_cmd()) --startup-file=no -e $code`
            cmd = addenv(cmd, "MAKIERC" => path, "JULIA_LOAD_PATH" => join(Base.load_path(), Sys.iswindows() ? ";" : ":"))
            @test readchomp(cmd) == "false\n22"
        end

        @testset "the README shows the tested startup.jl hook" begin
            hook = read(joinpath(pkgdir(Makierc), "test", "startup_hook.jl"), String)
            for readme in ("README.md", "README.zh-CN.md")
                @test occursin(strip(hook), read(joinpath(pkgdir(Makierc), readme), String))
            end
        end

        @testset "create_config writes a template" begin
            path = joinpath(mktempdir(), "sub", "makierc.toml")
            Makierc.create_config(path)
            @test isfile(path)
            @test_throws ArgumentError Makierc.create_config(path)   # no overwrite

            # The template lists every setting.
            template = read(path, String)
            settings = Base.kwarg_decl(only(methods(Makierc.apply_style!)))
            @test isempty([k for k in settings if !occursin(Regex("^##? $k = ", "m"), template)])

            # Every setting is commented out, so the template changes nothing...
            withenv("MAKIERC" => path) do
                load_makie_config!(fontsize = 30)
            end
            @test current(:fontsize) == 30

            # ...and its values are the built-in defaults.
            uncommented = replace(read(path, String), r"^# (\w+ = )"m => s"\1")
            load_with(uncommented)
            @test current(:fontsize) == 16
            @test current(:Lines, :linewidth) == 1.8
            @test current(:Axis, :xgridstyle).value ≈ [0, 3.7, 5.3]
            @test current(:Axis, :xminorticks) == IntervalsBetween(5)
            @test Makie.to_color(current(:Legend, :backgroundcolor)) == Makie.RGBAf(1, 1, 1, 0.6)
            @test Makie.MathTeXEngine.get_texfont_family().fonts[:regular] |> basename == "STIXGeneral.ttf"

            # The palette example is the full Makierc.MPL_PALETTE, ready to uncomment.
            load_with(replace(read(path, String), r"^## (palette = )"m => s"\1"))
            @test to_value(current(:palette)[:color]) == Makierc.MPL_PALETTE.color
        end
    end

    @testset "misspelled keywords raise an error" begin
        @test_throws MethodError load_makie_config!(linewidth_typo = 2)
    end
end
