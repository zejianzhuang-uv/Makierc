# Makierc: apply your plot style whenever Makie is loaded (CairoMakie, GLMakie, ...)
push!(Base.package_callbacks, function (pkg)
    pkg.name == "Makie" || return
    try
        @eval Main using Makierc
    catch err
        @warn "Makierc could not be loaded" exception = err
    end
end)
