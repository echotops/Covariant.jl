isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))

"""
Examples from the docs page reference/SurfacesPaths #plot-surface
"""
function ref_surfaces_paths_plot_surface()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        fig = Figure()
        ax3 = Axis3(fig[1, 1])

        plot_surface!(ax3, M)
    end
    @ex begin
        # Custom colormap and transparency
        plot_surface!(ax3, M, colormap=:plasma, alpha=0.8)
    end
    @ex begin
        # Any embedding works: a Klein bottle, a Möbius strip and a catenoid
        klein(a, b) = [(2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*cos(a),
                       (2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*sin(a),
                       sin(a/2)*sin(b) + cos(a/2)*sin(2b)]
        mobius(a, b) = [(1 + b/2*cos(a/2))*cos(a), (1 + b/2*cos(a/2))*sin(a), b/2*sin(a/2)]
        catenoid(a, b) = [cosh(b)*cos(a), cosh(b)*sin(a), b]

        @variables u v
        K = Manifold((u, v), klein; ranges=(range(0, 2π, 120), range(0, 2π, 60)))
        surfaces = [
            K,
            Manifold((u, v), mobius; ranges=(range(0, 2π, 120), range(-1, 1, 20))),
            Manifold((u, v), catenoid; ranges=(range(0, 2π, 80), range(-1.3, 1.3, 40))),
        ]

        fig = Figure()
        for (i, S) in enumerate(surfaces)
            plot_surface!(Axis3(fig[1, i]), S, colormap=[:grey, :lightblue])
        end
    end
    @ex begin
        # The Klein bottle crosses itself in 3D, but not in its own coordinates, so its geodesics are fine
        fig = Figure()
        ax3 = Axis3(fig[1, 1])
        plot_surface!(ax3, K, alpha=0.85)
        for (x0, v0) in [([0.5, 1.0], [1.0, 0.3]), ([3.0, 4.0], [1.0, -0.5])]
            trajectory = solve_geodesic(K, x0, v0, range(0.0, 14.0, 500))
            plot_path!(ax3, K, trajectory, linewidth=3)
        end
    end
    return fig
end

"""
Examples from the docs page reference/SurfacesPaths #plot-path
"""
function ref_surfaces_paths_plot_path()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        λ(t) = [t - π/2, t^3 - 3t + π/2]
        times = range(0, 1.0, 50)
        plot_path!(ax3, M, λ, times)
    end
    @ex begin
        # A closed path — a latitude circle at θ = π/3
        circle(t) = [π/3, t]
        plot_path!(ax3, M, circle, range(0, 2π, 100),
            color=:red, linewidth=3)
    end
    return fig
end

"""
Examples from the docs page reference/SurfacesPaths #embedding-basis
"""
function ref_surfaces_paths_embedding_basis()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex result begin
        embedding(u, v) = [cos(v)*sin(u), sin(v)*sin(u), cos(u)]
        embedding_basis(embedding, [π/2, 0.0])
        # Docs output:
        #   2-element Vector{Vector{Float64}}:
        #    [6.123233995736766e-17, 0.0, -1.0]
        #    [0.0, 1.0, -0.0]
    end
    @ex begin
        # A Manifold built from an embedding finds these vectors itself,
        # so vectors can be plotted without writing out a basis
        @variables θ φ
        M = Manifold((θ, φ), embedding;
            ranges=(range(0.1, π-0.1, 20), range(0, 2π, 20)))
        plot_vectors!(ax3, M, Tensor([sin(θ), cos(φ)]), spacing=2, normalize=true)
    end
    return fig
end

"""
Examples from the docs page reference/SurfacesPaths #embed-revolution
"""
function ref_surfaces_paths_embed_revolution()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # The space around a black hole, a slice of constant time, with its horizon at r = 2m
        @variables r
        m = 1.0
        g = Tensor([1 / (1 - 2m / r) 0; 0 r^2], :co, :co)
        Space = Manifold((r, φ), g; ranges=(range(2.0001, 9, 120), range(0, 2π, 120)))
        S = embed_revolution(Space)

        plot_surface!(ax3, S, colormap=[:grey, :lightblue])
    end
    @ex begin
        # A particle with some angular momentum is deflected on its way past. S has the same metric,
        # so it can be solved on directly, and the part inside the ranges is plotted
        trajectory = solve_geodesic(S, [8.5, 0.0], [-0.5, 0.058], range(0.0, 40.0, 1600))
        inside = findall(p -> 2.03 < p[1] < 8.9, trajectory.positions)
        plot_path!(ax3, S, t -> trajectory.solution(t)[1:2], trajectory.times[inside], color=:orange, linewidth=4)
    end
    return fig
end
