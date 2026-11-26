isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))

"""
Examples from the docs page reference/CovectorFields #covectors
"""
function ref_covector_fields_covectors()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # The differential of a function on a flat chart. Its lines are along the contours of the function,
        # close together where it changes quickly and sparse near its saddle at the origin
        @variables u v
        f = u^2 - v^2
        ∂ = PartialDerivative((u, v))
        df = (∂[:i] * f).tensor

        Fine = Manifold((u, v); ranges=(range(-2, 2, 40), range(-2, 2, 40)))
        # An odd number of points each way, so there are points on both axes
        F = Manifold((u, v); ranges=(range(-1.5, 1.5, 7), range(-1.5, 1.5, 7)))

        fig = Figure()
        ax = Axis(fig[1, 1], aspect=DataAspect())
        plot_scalar!(ax, Fine, f, colormap=:grays)
        plot_covectors!(ax, F, df)
    end
    @ex begin
        # On the sphere. The lines are drawn through the embedding, so they lie on the surface, and the cells
        # shrink toward the poles, where the points crowd
        g = sin(θ)^2 * cos(φ)
        dg = (PartialDerivative((θ, φ))[:i] * g).tensor

        N = Manifold((θ, φ), embedding; ranges=(range(0.5, π - 0.5, 9), range(0, 2π, 17)[1:end-1]))
        plot_scalar!(ax3, M, g, colormap=:grays)
        plot_covectors!(ax3, N, dg, size=0.5)
    end
    return fig
end

"""
Examples from the docs page reference/CovectorFields #covectors-positions
"""
function ref_covector_fields_covectors_positions()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # The plane in polar coordinates, with the embedding into the plane, at rings of points with more
        # points on the larger rings. The covector dr has the circles of constant r as its lines, and dθ (blue)
        # has the rays, which are farther apart the farther out they are
        @variables r t
        polar(a, b) = [a*cos(b), a*sin(b)]
        P = Manifold((r, t), polar)
        points = [[r, 2π * k / n] for r in 0.5:0.5:2.5 for n in (4 * ceil(Int, 3r),) for k in 0:n-1]

        fig = Figure()
        ax = Axis(fig[1, 1], aspect=DataAspect())
        plot_covectors!(ax, P, points, fill(Tensor([1, 0]'), length(points)),
            colormap=[:orange, :orange])
        plot_covectors!(ax, P, points, fill(Tensor([0, 1]'), length(points)),
            colormap=[:royalblue, :royalblue])
    end
    @ex begin
        # The coordinate covectors dθ (orange) and dφ (blue) form a grid of cells at each point, as large as
        # the room they have, so they are narrower toward the poles
        points = [[a, b] for a in range(0.5, π - 0.5, 9) for b in range(0, 2π, 17)[1:end-1]]
        plot_surface!(ax3, M)
        plot_covectors!(ax3, M, points, fill(Tensor([1.0, 0.0]'), length(points)),
            size=0.5, colormap=[:orange, :orange])
        plot_covectors!(ax3, M, points, fill(Tensor([0.0, 1.0]'), length(points)),
            size=0.5, colormap=[:royalblue, :royalblue])
    end
    return fig
end
