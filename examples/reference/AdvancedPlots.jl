isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))

"""
Examples from the docs page reference/AdvancedPlots #plot-indicatrix
"""
function ref_advanced_plots_plot_indicatrix()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # A map of the globe by longitude and latitude stretches east-west toward the poles
        @variables lon lat
        earth(l, a) = [cos(a)*cos(l), cos(a)*sin(l), sin(a)]
        E = Manifold((lon, lat), earth; ranges=(range(-π, π, 15), range(-1.1, 1.1, 7)))

        fig = Figure()
        ax1 = Axis(fig[1, 1], aspect=DataAspect())
        plot_indicatrix!(ax1, E, radius=0.09)
    end
    @ex begin
        # The Mercator map keeps the circles round, which is why it preserves angles
        # and so is used for navigation, but they grow toward the poles, so it distorts area
        @variables y
        mercator(l, y) = [cos(l) / cosh(y), sin(l) / cosh(y), tanh(y)]
        Mer = Manifold((lon, y), mercator; ranges=(range(-π, π, 13), range(-1.5, 1.5, 9)))

        ax2 = Axis(fig[1, 2], aspect=DataAspect())
        plot_indicatrix!(ax2, Mer, radius=0.08, color=:orange)
    end
    @ex begin
        # The hyperbolic plane has no embedding in 3D, but can be drawn in its chart. Circles
        # of the same hyperbolic radius shrink toward the edge, which is infinitely far away
        @variables x y
        disk = Manifold((x, y), Tensor([4/(1 - x^2 - y^2)^2 0; 0 4/(1 - x^2 - y^2)^2], :co, :co);
            ranges=(range(-1, 1, 15), range(-1, 1, 15)))

        fig = Figure()
        ax1 = Axis(fig[1, 1], aspect=DataAspect())
        plot_indicatrix!(ax1, disk, radius=0.2, keep=p -> p[1]^2 + p[2]^2 < 0.93)

        # Its geodesics are circular arcs, and its wavefronts are circles
        ax2 = Axis(fig[1, 2], aspect=DataAspect())
        fan = geodesic_fan(disk, [0.45, 0.0], range(0.0, 5.0, 100); directions=120)
        for trajectory in fan[1:5:end]
            plot_path!(ax2, disk, trajectory, color=:grey)
        end
        plot_wavefronts!(ax2, disk, fan, every=14)
    end
    return fig
end

"""
Examples from the docs page reference/AdvancedPlots #plot-wavefronts
"""
function ref_advanced_plots_plot_wavefronts()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # Waves from a point on a torus wrap around the tube, and meet themselves on the far side
        @variables θ φ
        torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
        T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))

        fig = Figure()
        ax1 = Axis3(fig[1, 1])
        plot_surface!(ax1, T, alpha=0.35)
        fan = geodesic_fan(T, [π/2, 0.0], range(0.0, 5.5, 111); directions=5000)
        plot_wavefronts!(ax1, T, fan, every=22, linewidth=3)
    end
    @ex begin
        # The same on a Klein bottle, which crosses itself in 3D
        @variables u v
        klein(a, b) = [(2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*cos(a),
                       (2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*sin(a),
                       sin(a/2)*sin(b) + cos(a/2)*sin(2b)]
        K = Manifold((u, v), klein; ranges=(range(0, 2π, 120), range(0, 2π, 60)))

        ax2 = Axis3(fig[1, 2])
        plot_surface!(ax2, K, alpha=0.35)
        fan = geodesic_fan(K, [π/2, 3π/2], range(0.0, 4.5, 91); directions=500)
        plot_wavefronts!(ax2, K, fan, every=18, linewidth=3)
    end
    return fig
end

"""
Examples from the docs page reference/AdvancedPlots #plot-curvature-lines
"""
function ref_advanced_plots_plot_curvature_lines()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # On a torus they are the circles around the tube, and around the ring
        @variables θ φ
        torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
        T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))

        fig = Figure()
        ax1 = Axis3(fig[1, 1])
        plot_surface!(ax1, T)
        for θ0 in range(0.3, 2π, 11)[1:end-1]
            plot_curvature_lines!(ax1, T, 1; seeds=[[θ0, 0.3]], length=20.0, color=:orange, linewidth=3)
        end
        for φ0 in range(0.3, 2π, 17)[1:end-1]
            plot_curvature_lines!(ax1, T, 2; seeds=[[0.3, φ0]], length=7.0, linewidth=3)
        end
    end
    @ex begin
        # A monkey saddle has an umbilic at the origin, where the lines fan out in three directions
        monkey(a, b) = [a, b, (a^3 - 3a*b^2) / 3]
        @variables x y
        Monkey = Manifold((x, y), monkey; ranges=(range(-1.3, 1.3, 90), range(-1.3, 1.3, 90)))

        ax2 = Axis3(fig[1, 2], elevation=1.3)
        plot_surface!(ax2, Monkey)
        seeds = [[r*cos(t + o), r*sin(t + o)] for (r, o) in ((0.95, 0.0), (0.5, π/12)) for t in range(0, 2π, 13)[1:end-1]]
        plot_curvature_lines!(ax2, Monkey, 1; seeds, length=1.3, color=:orange, linewidth=3)
        plot_curvature_lines!(ax2, Monkey, 2; seeds, length=1.3, linewidth=3)
    end
    return fig
end

"""
Examples from the docs page reference/AdvancedPlots #plot-lightcones
"""
function ref_advanced_plots_plot_lightcones()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex begin
        # Outside a black hole of mass m, in Schwarzschild's static coordinates, the cones narrow
        # toward the horizon at r = 2m, where light that is going outward stays put
        @variables t r v
        m = 1.0
        static = Manifold((r, t), Tensor([1 / (1 - 2m / r) 0; 0 -(1 - 2m / r)], :co, :co);
            ranges=(range(2.2, 5.2, 7), range(0, 6, 7)))

        fig = Figure()
        ax1 = Axis(fig[1, 1], aspect=DataAspect())
        plot_lightcones!(ax1, static, scale=0.3)
    end
    @ex begin
        # In Eddington-Finkelstein coordinates the same spacetime reaches inside the horizon. The cones
        # tip over, and inside every future direction points toward smaller r
        ef = Manifold((r, v), Tensor([0 1; 1 -(1 - 2m / r)], :co, :co);
            ranges=(range(0.5, 5.0, 10), range(0, 6, 7)))

        ax2 = Axis(fig[1, 2], aspect=DataAspect())
        plot_lightcones!(ax2, ef, scale=0.3)
    end
    return fig
end
