isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))

"""
Examples from the docs page reference/ScalarFields #plot-scalar
"""
function ref_scalar_fields_plot_scalar()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # On a flat chart
        fig = Figure()
        ax = Axis(fig[1, 1])

        @variables u v
        F = Manifold((u, v); ranges=(range(-π, π, 100), range(-π, π, 100)))
        plot_scalar!(ax, F, sin(u) * cos(v))
    end
    @ex begin
        # The Ricci scalar on the sphere
        fig = Figure()
        ax3 = Axis3(fig[1, 1])

        @variables θ φ
        embedding(u, v) = [cos(v)*sin(u), sin(v)*sin(u), cos(u)]
        M = Manifold((θ, φ), embedding;
            ranges=(range(0.01, π, 50), range(0, 2π, 50)), simple=true)

        R = ricci_scalar(M)
        s = plot_scalar!(ax3, M, R, colormap=:RdBu, colorrange=(0, 2))
        Colorbar(fig[1, 2], s)
    end
    @ex begin
        # An arbitrary symbolic field on the sphere
        plot_scalar!(ax3, M, sin(θ)^2 * cos(φ), colormap=:plasma)
    end
    @ex begin
        # The Gaussian curvature of a torus, found from its embedding alone
        fig = Figure()
        ax3 = Axis3(fig[1, 1])

        @variables θ φ
        torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
        M = Manifold((θ, φ), torus; ranges=(range(0, 2π, 90), range(0, 2π, 180)))

        K = gaussian_curvature(M)
        s = plot_scalar!(ax3, M, K, colormap=:RdBu, colorrange=(-1, 1))
        Colorbar(fig[1, 2], s)
    end
    return fig
end

"""
Examples from the docs page reference/ScalarFields #plot-contours
"""
function ref_scalar_fields_plot_contours()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # On a flat chart, over the field itself
        fig = Figure()
        ax = Axis(fig[1, 1], aspect=DataAspect())

        @variables u v
        F = Manifold((u, v); ranges=(range(-π, π, 120), range(-π, π, 120)))
        f = sin(u) * cos(v)
        plot_scalar!(ax, F, f, colormap=:grays)
        plot_contours!(ax, F, f, levels=13, colormap=:viridis)
    end
    @ex begin
        # On the sphere, where the contours lie on the surface
        fig = Figure()
        ax3 = Axis3(fig[1, 1], aspect=:data)

        @variables θ φ
        embedding(u, v) = [cos(v)*sin(u), sin(v)*sin(u), cos(u)]
        M = Manifold((θ, φ), embedding; ranges=(range(0.01, π - 0.01, 120), range(0, 2π, 240)))
        f = sin(θ)^2 * cos(φ)
        plot_scalar!(ax3, M, f, colormap=:grays)

        # Levels can also be given as values
        plot_contours!(ax3, M, f, levels=-1:0.2:1, colormap=:viridis)
    end
    return fig
end
