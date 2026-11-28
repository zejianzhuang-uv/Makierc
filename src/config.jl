# The Makierc config file: a TOML file that works like matplotlib's matplotlibrc.

const CONFIG_NAME = "makierc.toml"

"""
    config_dir()

The Makierc config directory, chosen like matplotlib's: `MAKIERC_CONFIGDIR` if it is set; on
Linux, `\$XDG_CONFIG_HOME/makierc` or `~/.config/makierc`; on other systems, `~/.makierc`.
"""
function config_dir()
    dir = get(ENV, "MAKIERC_CONFIGDIR", "")
    isempty(dir) || return dir
    if Sys.islinux() || Sys.isfreebsd()
        xdg = get(ENV, "XDG_CONFIG_HOME", "")
        return joinpath(isempty(xdg) ? joinpath(homedir(), ".config") : xdg, "makierc")
    end
    return joinpath(homedir(), ".makierc")
end

"""
    config_path()

The config file Makierc uses, or `nothing`. Like matplotlib, it takes the first file it finds:

1. `makierc.toml` in the current directory
2. `\$MAKIERC`, if it is a file
3. `\$MAKIERC/makierc.toml`
4. `makierc.toml` in [`config_dir()`](@ref Makierc.config_dir)
"""
function config_path()
    candidates = [CONFIG_NAME]
    env = get(ENV, "MAKIERC", "")
    isempty(env) || push!(candidates, env, joinpath(env, CONFIG_NAME))
    push!(candidates, joinpath(config_dir(), CONFIG_NAME))
    i = findfirst(isfile, candidates)
    return isnothing(i) ? nothing : abspath(candidates[i])
end

# Makierc settings whose Julia value cannot be written directly in TOML.
toml_linestyle(v::AbstractVector) = Linestyle(Float64.(v))
toml_linestyle(v::AbstractString) = Symbol(v)
toml_minorticks(n::Integer) = IntervalsBetween(n)
toml_color(v::AbstractString) = v
toml_color(v::AbstractVector) = (String(v[1]), Float64(v[2]))
toml_padding(v::Real) = v
toml_padding(v::AbstractVector) = Tuple(v)
toml_palette(v::AbstractVector) = (color = Makie.to_color.(v), patchcolor = Makie.to_color.(v))

const TOML_CONVERTERS = Dict{Symbol, Function}(
    :xgridstyle => toml_linestyle,
    :ygridstyle => toml_linestyle,
    :xminorticks => toml_minorticks,
    :yminorticks => toml_minorticks,
    :legend_backgroundcolor => toml_color,
    :legend_framecolor => toml_color,
    :figure_padding => toml_padding,
    :palette => toml_palette,
)

# Plain Makie attributes: TOML arrays become tuples, tables become named tuples, and a string
# that starts with a colon becomes a symbol (TOML has no symbols): ":dash" is `:dash`.
toml_attribute(v::AbstractString) = startswith(v, ':') && length(v) > 1 ? Symbol(v[2:end]) : v
toml_attribute(v::AbstractVector) = Tuple(toml_attribute.(v))
toml_attribute(d::AbstractDict) = (; (Symbol(k) => toml_attribute(v) for (k, v) in d)...)
toml_attribute(v) = v

# The attribute names a section may set: a `Set`, `:any` when Makie does not list them, or
# `nothing` for a name that is not a Makie block, plot type or theme entry.
# `attribute_names` and `MAKIE_DEFAULT_THEME` are Makie internals.
function section_attributes(name::Symbol)
    T = isdefined(Makie, name) ? getfield(Makie, name) : nothing
    if T isa Type && (T <: Makie.Block || T <: Makie.Plot)
        names = Makie.attribute_names(T)
        return isnothing(names) ? :any : Set(names)
    end
    return name in keys(Makie.MAKIE_DEFAULT_THEME) ? :any : nothing
end

bad_entry(what, path) = @warn "Bad $what in the Makierc config file $path; it is ignored."

"""
    read_config(path = config_path())

Read the config file at `path`. Returns the Makierc settings as a `NamedTuple` of
`load_makie_config!` keywords, and the plain Makie attributes (sections such as `[Axis]`, and
top-level theme entries such as `size`) as a `Dict`. Like matplotlib, a bad key or value only gives
a warning and is skipped.
"""
function read_config(path = config_path())
    theme = Dict{Symbol, Any}()
    isnothing(path) && return (;), theme
    raw = try
        TOML.parsefile(path)
    catch err
        msg = sprint(showerror, err)
        throw(ArgumentError("cannot read the Makierc config file $path:\n$msg"))
    end
    known = Base.kwarg_decl(only(methods(apply_style!)))
    settings = Pair{Symbol, Any}[]
    for (key, value) in raw
        name = Symbol(key)
        if name in known
            convert_value = get(TOML_CONVERTERS, name, identity)
            try
                push!(settings, name => convert_value(value))
            catch
                bad_entry("value $(repr(value)) for `$key`", path)
            end
        elseif value isa AbstractDict
            allowed = section_attributes(name)
            if isnothing(allowed)
                bad_entry("section `[$key]` (not a Makie block or plot type)", path)
                continue
            end
            attributes = Pair{Symbol, Any}[]
            for (attr, v) in value
                if allowed === :any || Symbol(attr) in allowed
                    push!(attributes, Symbol(attr) => toml_attribute(v))
                else
                    bad_entry("attribute `$attr` in section `[$key]`", path)
                end
            end
            isempty(attributes) || (theme[name] = (; attributes...))
        elseif name in keys(Makie.MAKIE_DEFAULT_THEME)
            theme[name] = toml_attribute(value)
        else
            bad_entry("key `$key`", path)
        end
    end
    return (; settings...), theme
end

const CONFIG_TEMPLATE = """
## Makierc config file, read by `using Makierc` and by each `load_makie_config!()`.
## Like matplotlib, Makierc uses the first file it finds: makierc.toml in the current directory,
## then \$MAKIERC (a file, or a directory with makierc.toml), then the config directory
## (Makierc.config_dir(): ~/.makierc on macOS, ~/.config/makierc on Linux).
##
## Remove the `# ` in front of a setting to change it. The values shown are the defaults.
## Keywords passed to `load_makie_config!` win over these settings.

## Lines and markers
# lw = 1.8
# markersize = 15

## Fonts
# fontsize = 16
# font_regular = "Times New Roman"
## LaTeX font: "STIX", "NewComputerModern", "TeXGyrePagella", "TeXGyreHeros" or "LucioleMath"
# font_latex = "STIX"

## Grid
# grid = true
## Dash pattern of the grid lines, or a name such as "dash" or "dot"
# xgridstyle = [0, 3.7, 5.3]
# ygridstyle = [0, 3.7, 5.3]
# xgridcolor = "#b0b0b0"
# ygridcolor = "#b0b0b0"
# xgridwidth = 0.8
# ygridwidth = 0.8

## Ticks
# k_ideal = 5
# k_min = 4
# k_max = 10
## Tick direction: 1 is inward, 0 is outward
# xtickalign = 1
# ytickalign = 1
# xticksmirrored = true
# yticksmirrored = true
## minorticks = false turns off all minor ticks
# minorticks = true
# xminorticksvisible = true
# yminorticksvisible = true
# xminortickalign = 1
# yminortickalign = 1
## Number of intervals between two major ticks
# xminorticks = 5
# yminorticks = 5

## Legend: a colour, or [colour, alpha]
# legend_backgroundcolor = ["white", 0.6]
# legend_framecolor = ["black", 0.3]
# legend_framewidth = 1.5

## Figure: these have no default, so Makie's own value is used
## figure_padding = 10   # or [left, right, bottom, top]
## The 16 colours of Makierc.MPL_PALETTE; remove the `## ` to use them
## palette = ["#009AFA", "#F06073", "#3EA44E", "#ED5E93", "#E36F47", "#C371D2", "#AC8E18", "#00AAAE", "#C68225", "#00A98D", "#8E971E", "#00A9CC", "#9B7FE9", "#618DF6", "#DD65B6", "#6C9F33"]

## Any other Makie attribute, like matplotlib's `axes.linewidth: 2`.
## Use a section named after a Makie block or plot type, or a dotted key such as
## `Axis.spinewidth = 2`. Arrays become tuples, and a string that starts with a colon is a
## Julia symbol (":dash" is :dash). Sections are applied last, so they win.
## [Axis]
## spinewidth = 2
## [Lines]
## linestyle = ":dash"
## [Legend]
## framevisible = false
## Top-level Makie theme entries work too:
## size = [600, 450]
"""

"""
    create_config(path = joinpath(config_dir(), "makierc.toml"))

Write a config file template to `path`, with every setting and its default value commented out.
An existing file is never overwritten.
"""
function create_config(path = joinpath(config_dir(), CONFIG_NAME))
    ispath(path) && throw(ArgumentError("$path already exists; Makierc does not overwrite it"))
    mkpath(dirname(path))
    write(path, CONFIG_TEMPLATE)
    @info "Makierc config file written to $path"
    return path
end
