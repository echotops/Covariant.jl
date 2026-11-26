"""
Plot an embedded surface in an Axis3

plot_surface!(ax, M; kwargs...)

M is a Manifold with an embedding and ranges.
"""
function plot_surface!(args...; kwargs...)
    error("Load GLMakie before using plot_surface!")
end

"""
Plot a scalar field on a manifold: a heatmap if flat, a coloring of the surface if embedded

plot_scalar!(ax, M, f; kwargs...)
"""
function plot_scalar!(args...; kwargs...)
    error("Load GLMakie before using plot_scalar!")
end

"""
Plot the contour lines of a scalar field on a manifold, the curves where it is constant

plot_contours!(ax, M, f; levels=10, colormap=:viridis, kwargs...)

f is a symbolic expression in the coordinates of M. `levels` is a number of evenly spaced levels between the smallest
and largest values of f on the ranges of M, or a collection of the values to draw. The contours are found in the chart
and drawn through the embedding, so on a surface they lie on it. They are the global version of the level lines of the
covector df, which `plot_covectors!` draws locally, and need no metric. The lines are colored by their level.
"""
function plot_contours!(args...; kwargs...)
    error("Load GLMakie before using plot_contours!")
end

"""
Plot a vector field over a manifold, or individual vectors at given positions

plot_vectors!(ax, M, X; spacing=1, normalize=false, kwargs...)
plot_vectors!(ax, M, positions, Xs; normalize=false, kwargs...)
"""
function plot_vectors!(args...; kwargs...)
    error("Load GLMakie before using plot_vectors!")
end

"""
Plot a covector field over a manifold as the level lines of the covectors, or covectors at given positions

plot_covectors!(ax, M, α; spacing=1, size=0.8, lines=3, kwargs...)
plot_covectors!(ax, M, positions, αs; size=0.8, lines=3, kwargs...)

α is a (0, 1)-tensor. At each point a covector is drawn as `lines` of its level lines, one unit of the covector apart,
so a vector that crosses n of them has value n. A larger covector has closer lines, and the lines are colored from low
to high. No metric is needed to draw them. Each line follows the direction the covector field sends to zero, so it
curves where the field changes, and on a surface it is drawn through the embedding and stays on the surface.
Covectors given at positions have no field around them, so their lines are straight in the chart.

Each covector is drawn in a cell as large as `size` times the distance, as drawn, to the nearest other point, so the
pictures fill the room they have and shrink where the points crowd, as they do near the poles of a sphere. In its
cell, the covector of median value per drawn length has its lines a quarter of a cell apart, and the others in
proportion, between a tenth and a half of a cell, so that the lines stay in their cell.
"""
function plot_covectors!(args...; kwargs...)
    error("Load GLMakie before using plot_covectors!")
end

"""
Plot a parametric path on a manifold

plot_path!(ax, M, path, times; kwargs...)
"""
function plot_path!(args...; kwargs...)
    error("Load GLMakie before using plot_path!")
end

"""
Plot the unit circles of a metric, which show how a chart stretches and shrinks the surface

plot_indicatrix!(ax, M; spacing=1, radius=1, keep=Returns(true), kwargs...)

At each point of the grid, draws the set of tangent vectors of length `radius`, in the metric of M. On a 2D
axis they are drawn in the chart's own plane, where they are ellipses that are round where the chart
preserves angles and equal where it preserves area. On an Axis3 they are drawn as circles on the embedded
surface. `keep` is a function of a coordinate point that selects the points to draw at, to leave out those
outside the region of interest.
"""
function plot_indicatrix!(args...; kwargs...)
    error("Load GLMakie before using plot_indicatrix!")
end

"""
Plot the null directions of a 2-dimensional spacetime, the edges of its light cones

plot_lightcones!(ax, M; spacing=1, scale=1, timelike=:negative, kwargs...)

M has a Lorentzian metric in 2 dimensions. At each point of the grid, draws the two null lines, and shades the
timelike directions between them. `timelike` is `:negative` for the signature (-, +) and `:positive` for (+, -).
"""
function plot_lightcones!(args...; kwargs...)
    error("Load GLMakie before using plot_lightcones!")
end

"""
Plot the lines of principal curvature of an embedded surface

plot_curvature_lines!(ax, M, which; seeds, length=2.0, kwargs...)

`which` is 1 or 2, the smaller or larger principal curvature. A line is traced in both directions from each
seed, a coordinate point, until it has run for `length` in the metric or leaves the ranges of M.
"""
function plot_curvature_lines!(args...; kwargs...)
    error("Load GLMakie before using plot_curvature_lines!")
end

"""
Plot the wavefronts of a fan of geodesics, the points a given time along each of them

plot_wavefronts!(ax, M, fan; every=10, kwargs...)

`fan` is the result of geodesic_fan. A curve joins the points reached at every `every`-th time, and is
colored by that time.
"""
function plot_wavefronts!(args...; kwargs...)
    error("Load GLMakie before using plot_wavefronts!")
end
