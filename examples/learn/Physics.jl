isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))

"""
Examples from the docs page learn/Physics
"""
function learn_physics()
    @ex begin
        @variables θ φ
        sphere(a, b) = [sin(a)*cos(b), sin(a)*sin(b), cos(a)]

        # Jacobi metric at energy E = 0, in the region below the equator where the bob can be
        E = 0.0
        g = Tensor([E - cos(θ) 0; 0 (E - cos(θ))*sin(θ)^2], :co, :co)
        M = Manifold((θ, φ), g; ranges=(range(π/2 + 0.01, π - 0.01, 60), range(0, 2π, 100)), embedding=sphere)

        trajectory = solve_geodesic(M, [2.4, 0.0], [0.0, 1.2], range(0.0, 60.0, 3000))

        fig = Figure()
        ax = Axis3(fig[1, 1], aspect=:data, elevation=-1.5)
        plot_surface!(ax, M)
        plot_path!(ax, M, trajectory, color=:orange)
    end
    @ex result begin
        @variables θ t s
        V = -cos(θ)    # a pendulum with unit mass, length and gravity
        Pend = Manifold((θ, t, s), Tensor([1 0 0; 0 -2V 1; 0 1 0], :co, :co))

        # Start at the bottom with angular velocity ω. Taking dt/dτ = 1 makes the parameter the time
        ω = 1.0
        trajectory = solve_geodesic(Pend, [0.0, 0.0, 0.0], [ω, 1.0, -1 - ω^2 / 2], range(0.0, 10.0, 200))

        # The energy of a pendulum is conserved along it
        energy(x, v) = v[1]^2 / 2 - cos(x[1])
        energy(trajectory.positions[1], trajectory.velocities[1]), energy(trajectory.positions[end], trajectory.velocities[end])
        # Docs output:
        #   (-0.5, -0.4999999999972233)
    end
    @ex begin
        # The phase portrait: the angle against its rate of change, for different initial speeds
        fig = Figure()
        ax = Axis(fig[1, 1], xlabel="θ", ylabel="dθ/dt")
        for ω in 0.4:0.4:2.4, T in (16.0, -16.0)
            trajectory = solve_geodesic(Pend, [0.0, 0.0, 0.0], [ω, 1.0, -1 - ω^2 / 2], range(0.0, T, 800))
            points = [Point2f(p[1], v[1]) for (p, v) in zip(trajectory.positions, trajectory.velocities)]
            lines!(ax, points, color=ω ≈ 2 ? :orange : :royalblue)
            lines!(ax, [Point2f(-p[1], -p[2]) for p in points], color=ω ≈ 2 ? :orange : :royalblue)
        end
    end
    @ex begin
        @variables t r φ
        m = 1.0
        f = 1 - 2m / r
        Sch = Manifold((t, r, φ), Tensor([-f 0 0; 0 1/f 0; 0 0 r^2], :co, :co))
        xy(p) = Point2f(p[2]*cos(p[3]), p[2]*sin(p[3]))

        # A particle starting at r = 20 with a bit less than the speed of a circular orbit
        r0 = 20.0
        φdot = 0.88 * sqrt(m / r0^3)
        tdot = sqrt((1 + r0^2 * φdot^2) / (1 - 2m / r0))
        orbit = solve_geodesic(Sch, [0.0, r0, 0.0], [tdot, 0.0, φdot], range(0.0, 2000.0, 8000))

        fig = Figure()
        ax1 = Axis(fig[1, 1], aspect=DataAspect())
        lines!(ax1, xy.(orbit.positions))

        # Light from the left, aimed with impact parameter b, so some rays pass the hole and some fall in
        ax2 = Axis(fig[1, 2], aspect=DataAspect())
        for b in (3.0, 4.5, 5.1, 5.3, 6.0, 8.0, 12.0)
            R = 40.0
            ro, φo = sqrt(R^2 + b^2), atan(b, -R)
            vr, vφ = cos(φo), -sin(φo) / ro
            td = sqrt((vr^2 / (1 - 2m/ro) + ro^2 * vφ^2) / (1 - 2m/ro))
            photon = solve_geodesic(Sch, [0.0, ro, φo], [td, vr, vφ], range(0.0, 220.0, 5000))
            lines!(ax2, [xy(p) for p in photon.positions if 2.02 < p[2] < 120])
        end
    end
    @ex begin
        @variables l φ
        b = 1.0
        W = Manifold((l, φ), Tensor([1 0; 0 b^2 + l^2], :co, :co); ranges=(range(-3.5, 3.5, 140), range(0, 2π, 100)))
        S = embed_revolution(W)

        fig = Figure()
        ax = Axis3(fig[1, 1], aspect=:data, azimuth=0.0, elevation=0.5)
        plot_surface!(ax, S, alpha=0.45)

        # Geodesics from one point, at different angles to the axis
        l0 = -3.0
        for α in (0.0, 0.12, 0.24, 0.32, 0.4, 0.5)
            trajectory = solve_geodesic(S, [l0, 0.0], [cos(α), sin(α) / sqrt(b^2 + l0^2)], range(0.0, 7.0, 400))
            plot_path!(ax, S, trajectory, linewidth=3)
        end
    end
    @ex result begin
        @variables t x y
        h = 0.6
        plus = Tensor([-1 0 0; 0 1 + h*cos(t) 0; 0 0 1 - h*cos(t)], :co, :co)
        Wave = Manifold((t, x, y), plus)

        # A particle at rest stays where it is, so it is a geodesic
        rest = solve_geodesic(Wave, [0.0, 0.7, 0.3], [1.0, 0.0, 0.0], range(0.0, 10.0, 50))
        round.(rest.positions[end], digits=6)
        # Docs output:
        #   3-element Vector{Float64}:
        #    10.0
        #     0.7
        #     0.3
    end
    @ex begin
        # A ring of particles, shown in proper distances at four times in a cycle
        ring = [[cos(a), sin(a)] for a in range(0, 2π, 25)[1:end-1]]
        G = lambdify(plus, (t,))

        fig = Figure()
        for (col, τ) in enumerate(range(0, 3π/2, 4))
            ax = Axis(fig[1, col], aspect=DataAspect())
            spatial = G((τ,))[2:3, 2:3]
            points = [Point2f(sqrt(spatial) * p) for p in ring]
            scatter!(ax, points)
        end
    end
    return fig
end
