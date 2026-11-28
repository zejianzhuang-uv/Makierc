# Draw the images of the README tutorial into docs/images.
# Run from the package folder, in an environment with CairoMakie and Makierc:
#     julia --project=<env> docs/make_images.jl
using CairoMakie, Makierc

out(name) = joinpath(@__DIR__, "images", name)

# Section 1
x = 0:0.1:2π
fig = Figure()
ax = Axis(fig[1, 1]; xlabel = "x", ylabel = "y", title = "My first figure")
lines!(ax, x, sin.(x); label = "sin(x)")
lines!(ax, x, cos.(x); label = "cos(x)")
axislegend(ax)
savefig(out("first_figure.png"), fig; transparent = false)

# Section 7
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

savefig(out("two_panels.png"), fig; transparent = false)
