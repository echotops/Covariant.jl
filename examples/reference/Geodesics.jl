isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))

"""
Examples from the docs page reference/Geodesics #trajectory
"""
function ref_geodesics_trajectory()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        trajectory = solve_geodesic(M, [π/2, π/6], [0.5, -0.5], range(0.0, 15.0, 250))

        trajectory.positions[1]    # [π/2, π/6]
        trajectory.velocities[1]   # [0.5, -0.5]
    end
    return fig
end

"""
Examples from the docs page reference/Geodesics #solve-geodesic
"""
function ref_geodesics_solve_geodesic()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        x0 = [π/2, π/6]
        v0 = [0.5, -0.5]
        times = range(0.0, 15.0, 250)

        trajectory = solve_geodesic(M, x0, v0, times)
        plot_path!(ax3, M, trajectory, color=:lightblue, linewidth=5)
    end
    @ex begin
        # Plot tangent vectors along a shorter stretch of the geodesic
        trajectory = solve_geodesic(M, x0, v0, range(0.0, 4.4, 110))
        plot_path!(ax3, M, trajectory, color=:lightblue, linewidth=3)
        plot_vectors!(ax3, M, trajectory, spacing=10,
            normalize=true, lengthscale=0.25, colormap=:viridis)
    end
    @ex begin
        # Geodesics in any dimension: flat space in spherical coordinates
        @variables r th ph
        M3 = Manifold((r, th, ph), Tensor([1 0 0; 0 r^2 0; 0 0 (r*sin(th))^2], :co, :co))
        solve_geodesic(M3, [1.0, π/2, 0.0], [0.0, 0.0, 1.0], 0:0.25:1)
    end
    @ex begin
        # Geodesics on a torus, from its embedding alone
        @variables θ φ
        torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
        T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))

        plot_surface!(ax3, T, alpha=0.45)
        for (x0, v0) in [([0.3, 0.0], [1.0, 0.35]), ([1.6, 0.0], [0.7, 0.55])]
            trajectory = solve_geodesic(T, x0, v0, range(0.0, 45.0, 900))
            plot_path!(ax3, T, trajectory, linewidth=3)
        end
    end
    return fig
end

"""
Examples from the docs page reference/Geodesics #geodesic-fan
"""
function ref_geodesics_geodesic_fan()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex result begin
        fan = geodesic_fan(M, [π/2, 0.0], range(0.0, 3.0, 61); directions=24)

        # Every geodesic has unit speed
        length(fan), hypot(fan[1].velocities[1]...)
        # Docs output:
        #   (24, 1.0)
    end
    return fig
end
