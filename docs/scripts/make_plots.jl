using Covariant
using Symbolics
using LinearAlgebra
using GLMakie
using DifferentialEquations

const OUT = joinpath(@__DIR__, "..", "src", "assets", "learn")

# GLMakie's PNGs have no alpha channel, so the images use a solid background that matches the docs code blocks
const BACKGROUND = RGBf(0.039, 0.043, 0.055)
const SURFACE = RGBf(0.30, 0.33, 0.45)
const ACCENT = RGBf(0.486, 0.596, 1.0)
const WARM = RGBf(0.96, 0.66, 0.35)
const MUTED = RGBAf(0.60, 0.62, 0.70, 0.55)

@variables θ φ u v x y r t

sphere(a, b) = [cos(b)*sin(a), sin(b)*sin(a), cos(a)]
torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
saddle(a, b) = [a, b, (a^2 - b^2)/2]

# The poles are nudged in slightly, since the surface shading is degenerate exactly at them
unit_sphere() = Manifold((θ, φ), sphere; ranges=(range(1e-3, π - 1e-3, 70), range(0, 2π, 70)))

"""
A 3D scene with no axes, on the same background as the code blocks it appears in
"""
function scene3d(; size=(700, 525), azimuth=1.25π, elevation=0.32, aspect=:data)
    fig = Figure(; size, backgroundcolor=BACKGROUND)
    ax = Axis3(fig[1, 1]; aspect, azimuth, elevation, backgroundcolor=BACKGROUND, perspectiveness=0.25)
    hidedecorations!(ax)
    hidespines!(ax)
    return fig, ax
end

"""
A 2D scene with no axes
"""
function scene2d(; size=(700, 525))
    fig = Figure(; size, backgroundcolor=BACKGROUND)
    ax = Axis(fig[1, 1]; aspect=DataAspect(), backgroundcolor=BACKGROUND)
    hidedecorations!(ax)
    hidespines!(ax)
    return fig, ax
end

grey_surface(M, ax; kwargs...) = plot_surface!(ax, M; colormap=[SURFACE, SURFACE], kwargs...)

PLOTS = Dict{String, Function}()

# Surfaces beyond the sphere, torus and saddle
klein(a, b) = [(2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*cos(a), (2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*sin(a), sin(a/2)*sin(b) + cos(a/2)*sin(2b)]
mobius(a, b) = [(1 + b/2*cos(a/2))*cos(a), (1 + b/2*cos(a/2))*sin(a), b/2*sin(a/2)]
catenoid(a, b) = [cosh(b)*cos(a), cosh(b)*sin(a), b]
stereographic(p, q) = [2p, 2q, 1 - p^2 - q^2] / (p^2 + q^2 + 1)

klein_bottle() = Manifold((u, v), klein; ranges=(range(0, 2π, 120), range(0, 2π, 60)))

PLOTS["surfaces_gallery"] = function ()
    fig = Figure(size=(1500, 500), backgroundcolor=BACKGROUND)
    panels = [
        (klein_bottle(), (azimuth=1.3π, elevation=0.5)),
        (Manifold((u, v), mobius; ranges=(range(0, 2π, 120), range(-1, 1, 20))), (azimuth=1.2π, elevation=0.7)),
        (Manifold((u, v), catenoid; ranges=(range(0, 2π, 80), range(-1.3, 1.3, 40))), (azimuth=1.25π, elevation=0.35)),
    ]
    for (i, (M, view)) in enumerate(panels)
        ax = Axis3(fig[1, i]; aspect=:data, backgroundcolor=BACKGROUND, perspectiveness=0.25, view...)
        hidedecorations!(ax); hidespines!(ax)
        plot_surface!(ax, M, colormap=[SURFACE, ACCENT])
    end
    return fig
end

PLOTS["klein_geodesic"] = function ()
    M = klein_bottle()
    fig, ax = scene3d(azimuth=1.3π, elevation=0.5)
    plot_surface!(ax, M, colormap=[SURFACE, SURFACE], alpha=0.85)
    for (i, (x0, v0)) in enumerate([([0.5, 1.0], [1.0, 0.3]), ([3.0, 4.0], [1.0, -0.5])])
        trajectory = solve_geodesic(M, x0, v0, range(0.0, 14.0, 500))
        plot_path!(ax, M, trajectory, color=Makie.wong_colors()[i], linewidth=3)
    end
    return fig
end

PLOTS["stereographic"] = function ()
    # The chart (X, Y), drawn on the sphere it covers, with its basis vectors e_X and e_Y
    @variables X Y
    M = Manifold((X, Y), stereographic; ranges=(range(-4, 4, 120), range(-4, 4, 120)))
    fig, ax = scene3d(azimuth=1.25π, elevation=1.1)
    grey_surface(M, ax)
    for c in -1.5:0.5:1.5
        plot_path!(ax, M, t -> [c, t], range(-8, 8, 400), color=MUTED, linewidth=2)
        plot_path!(ax, M, t -> [t, c], range(-8, 8, 400), color=MUTED, linewidth=2)
    end
    points = [[p, q] for p in -1:0.5:1 for q in -1:0.5:1]
    plot_vectors!(ax, M, points, [Tensor([1.0, 0.0]) for _ in points], lengthscale=0.25, colormap=[ACCENT, ACCENT])
    plot_vectors!(ax, M, points, [Tensor([0.0, 1.0]) for _ in points], lengthscale=0.25, colormap=[WARM, WARM])
    return fig
end

PLOTS["surface"] = function ()
    fig, ax = scene3d()
    grey_surface(unit_sphere(), ax)
    return fig
end

PLOTS["surface_plasma"] = function ()
    fig, ax = scene3d()
    plot_surface!(ax, unit_sphere(), colormap=:plasma, alpha=0.8)
    return fig
end

PLOTS["path"] = function ()
    M = unit_sphere()
    fig, ax = scene3d()
    grey_surface(M, ax)
    λ(t) = [t - π/2, t^3 - 3t + π/2]
    plot_path!(ax, M, λ, range(0, 1.0, 50), color=ACCENT, linewidth=5)
    return fig
end

PLOTS["path_latitude"] = function ()
    M = unit_sphere()
    fig, ax = scene3d()
    grey_surface(M, ax)
    circle(t) = [π/3, t]
    plot_path!(ax, M, circle, range(0, 2π, 100), color=:red, linewidth=3)
    return fig
end

PLOTS["scalarfield"] = function ()
    M = Manifold((θ, φ), sphere; ranges=(range(0.01, π, 70), range(0, 2π, 70)), simple=true)
    fig, ax = scene3d()
    R = ricci_scalar(M)
    plot_scalar!(ax, M, R, colormap=:RdBu, colorrange=(0, 2))
    return fig
end

PLOTS["scalar_sphere"] = function ()
    fig, ax = scene3d()
    plot_scalar!(ax, unit_sphere(), sin(θ)^2 * cos(φ), colormap=:plasma)
    return fig
end

PLOTS["scalar_flat"] = function ()
    F = Manifold((x, y); ranges=(range(-π, π, 240), range(-π, π, 240)))
    fig, ax = scene2d()
    plot_scalar!(ax, F, sin(x) * cos(y))
    return fig
end

PLOTS["torus_curvature"] = function ()
    M = Manifold((θ, φ), torus; ranges=(range(0, 2π, 90), range(0, 2π, 180)))
    fig, ax = scene3d(elevation=0.55)
    K = gaussian_curvature(M)
    plot_scalar!(ax, M, K, colormap=:RdBu, colorrange=(-1, 1))
    return fig
end

PLOTS["vectorfield"] = function ()
    M = Manifold((θ, φ), sphere; ranges=(range(0.1, π - 0.1, 20), range(0, 2π, 20)))
    fig, ax = scene3d()
    grey_surface(unit_sphere(), ax)
    plot_vectors!(ax, M, Tensor([sin(θ), cos(φ)]), spacing=2, normalize=true, lengthscale=0.15, colormap=:magma)
    return fig
end

PLOTS["vectors_flat"] = function ()
    F = Manifold((x, y); ranges=(range(-2, 2, 30), range(-2, 2, 30)))
    fig, ax = scene2d()
    plot_vectors!(ax, F, Tensor([-y, x]), spacing=2, normalize=true, lengthscale=0.12)
    return fig
end

PLOTS["vectors_gradient"] = function ()
    M = Manifold((θ, φ), sphere; ranges=(range(0.1, π - 0.1, 20), range(0, 2π, 20)))
    fig, ax = scene3d()
    grey_surface(unit_sphere(), ax)
    ∂ = PartialDerivative((θ, φ))
    gradf = (∂[:i] * (sin(θ)^2 * cos(φ))).tensor
    plot_vectors!(ax, M, gradf, spacing=2, lengthscale=0.1, colormap=:RdBu)
    return fig
end

PLOTS["geodesic"] = function ()
    M = unit_sphere()
    fig, ax = scene3d()
    grey_surface(M, ax)
    trajectory = solve_geodesic(M, [π/2, π/6], [0.5, -0.5], range(0.0, 15.0, 250))
    plot_path!(ax, M, trajectory, color=ACCENT, linewidth=5)
    return fig
end

# A camera tilted off the normal of the plane of a great circle toward the middle of an arc of it,
# so the arc is seen face on and is not foreshortened at the edge of the sphere
function plane_view(M, trajectory)
    n_points = length(trajectory.positions)
    p, q, m = (M.embedding(trajectory.positions[i]...) for i in (1, n_points ÷ 4, n_points ÷ 2))
    n = [p[2]*q[3] - p[3]*q[2], p[3]*q[1] - p[1]*q[3], p[1]*q[2] - p[2]*q[1]]
    n ./= sqrt(sum(abs2, n))
    eye = 0.5 .* n .+ 0.85 .* m ./ sqrt(sum(abs2, m))
    return (azimuth=atan(eye[2], eye[1]), elevation=asin(eye[3] / sqrt(sum(abs2, eye))))
end

PLOTS["geodesic_tangents"] = function ()
    M = unit_sphere()
    trajectory = solve_geodesic(M, [π/2, π/6], [0.5, -0.5], range(0.0, 4.4, 110))
    fig, ax = scene3d(; plane_view(M, trajectory)...)
    grey_surface(M, ax)
    plot_path!(ax, M, trajectory, color=MUTED, linewidth=3)
    plot_vectors!(ax, M, trajectory, spacing=10, normalize=true, lengthscale=0.25, colormap=:viridis)
    return fig
end

PLOTS["vectors_geodesic"] = function ()
    M = unit_sphere()
    trajectory = solve_geodesic(M, [π/2, π/6], [0.5, -0.5], range(0.0, 5.0, 20))
    fig, ax = scene3d(; plane_view(M, trajectory)...)
    grey_surface(M, ax)
    plot_vectors!(ax, M, trajectory, normalize=true, lengthscale=0.25, colormap=:viridis)
    return fig
end

PLOTS["torus_geodesics"] = function ()
    M = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))
    fig, ax = scene3d(elevation=0.6)
    plot_surface!(ax, M, colormap=[SURFACE, SURFACE], alpha=0.8)
    starts = [([0.3, 0.0], [1.0, 0.35]), ([1.6, 0.0], [0.7, 0.55]), ([3.0, 0.0], [1.0, 0.25]), ([4.6, 0.0], [0.8, 0.5])]
    for (i, (x0, v0)) in enumerate(starts)
        trajectory = solve_geodesic(M, x0, v0, range(0.0, 30.0, 700))
        plot_path!(ax, M, trajectory, color=Makie.wong_colors()[i], linewidth=3)
    end
    return fig
end

PLOTS["ptvector"] = function ()
    M = unit_sphere()
    fig, ax = scene3d()
    grey_surface(M, ax)
    x0 = [π/4, 3π/4]
    v0 = [0.5, 2]
    trajectory = solve_parallel_transport(M, t -> x0 + v0 * t, [2, 0], range(0.0, 1.5, 15))
    plot_vectors!(ax, M, trajectory, which=:velocities, lengthscale=0.1, colormap=:reds)
    plot_vectors!(ax, M, trajectory, lengthscale=0.1, colormap=:ice)
    return fig
end

PLOTS["ptpath"] = function ()
    M = unit_sphere()
    fig, ax = scene3d()
    grey_surface(M, ax)
    path(t) = [0.4cos(t) + 0.1sin(2t) + π/3, 0.7sin(t) - 2π/3]
    trajectory = solve_parallel_transport(M, path, [2.0, -1.0], range(0.0, 2π, 101))
    plot_path!(ax, M, trajectory, color=ACCENT, linewidth=4)
    plot_vectors!(ax, M, trajectory, spacing=5, lengthscale=0.1, colormap=:ice)
    return fig
end

PLOTS["holonomy"] = function ()
    M = unit_sphere()
    fig, ax = scene3d(elevation=1.15, azimuth=1.5π)
    grey_surface(M, ax)
    loop(t) = [π/4, t]
    trajectory = solve_parallel_transport(M, loop, [1.0, 0.0], range(0.0, 2π, 200); abstol=1e-9, reltol=1e-9)
    plot_path!(ax, M, trajectory, color=ACCENT, linewidth=4)
    plot_vectors!(ax, M, trajectory, spacing=16, lengthscale=0.22, colormap=:ice)
    # The first and last vectors, which differ by the holonomy of the loop
    plot_vectors!(ax, M, trajectory.positions[[1]], [Tensor(trajectory.vectors[1])], lengthscale=0.45, colormap=[WARM, WARM])
    plot_vectors!(ax, M, trajectory.positions[[end]], [Tensor(trajectory.vectors[end])], lengthscale=0.45, colormap=[RGBf(1.0, 0.3, 0.3), RGBf(1.0, 0.3, 0.3)])
    return fig
end

PLOTS["geodesic_fan"] = function ()
    fig = Figure(size=(1100, 520), backgroundcolor=BACKGROUND)
    angles = range(0.12, 1.3, 9)
    colors = cgrad(:viridis, length(angles); categorical=true)

    S = unit_sphere()
    ax1 = Axis3(fig[1, 1]; aspect=:data, azimuth=0.5π, elevation=0.22, backgroundcolor=BACKGROUND, perspectiveness=0.25)
    hidedecorations!(ax1); hidespines!(ax1)
    grey_surface(S, ax1)
    for (i, α) in enumerate(angles)
        trajectory = solve_geodesic(S, [π/2, 0.0], [cos(α), sin(α)], range(0.0, π, 120))
        plot_path!(ax1, S, trajectory, color=colors[i], linewidth=3)
    end

    G = Manifold((u, v), saddle; ranges=(range(-1.6, 1.6, 60), range(-1.6, 1.6, 60)))
    ax2 = Axis3(fig[1, 2]; aspect=:data, azimuth=0.5π, elevation=0.55, backgroundcolor=BACKGROUND, perspectiveness=0.25)
    hidedecorations!(ax2); hidespines!(ax2)
    plot_surface!(ax2, G, colormap=[SURFACE, SURFACE])
    for (i, α) in enumerate(angles)
        trajectory = solve_geodesic(G, [0.0, 0.0], [cos(α), sin(α)], range(0.0, 1.4, 120))
        plot_path!(ax2, G, trajectory, color=colors[i], linewidth=3)
    end
    return fig
end

PLOTS["coordinate_change"] = function ()
    polar = (sqrt(x^2 + y^2), atan(y, x))
    e = transform(Basis([Tensor([1, 0]), Tensor([0, 1])]), (x, y), polar; to=(r, θ), inverse=(r*cos(θ), r*sin(θ)))
    e_r, e_θ = lambdify(e.elements[1], (r, θ)), lambdify(e.elements[2], (r, θ))

    fig, ax = scene2d(size=(640, 640))
    for radius in 1:3
        lines!(ax, [Point2f(radius * cos(t), radius * sin(t)) for t in range(0, 2π, 200)], color=MUTED, linewidth=1.5)
    end
    for angle in range(0, 2π, 17)[1:end-1]
        lines!(ax, [Point2f(0, 0), Point2f(3.3cos(angle), 3.3sin(angle))], color=MUTED, linewidth=1.5)
    end
    points = [(radius, angle) for radius in 1:3 for angle in range(0, 2π, 9)[1:end-1] .+ π/8]
    at = [Point2f(radius * cos(angle), radius * sin(angle)) for (radius, angle) in points]
    # e_θ has length r, so it grows away from the origin while e_r stays the same length
    arrows2d!(ax, at, [Vec2f(0.45 .* e_r((radius, angle))) for (radius, angle) in points], color=ACCENT)
    arrows2d!(ax, at, [Vec2f(0.45 .* e_θ((radius, angle))) for (radius, angle) in points], color=WARM)
    return fig
end


# Visual applications

# A 2D axis with the shared look, placed in a figure at the given position
function axis2d(fig, pos; kwargs...)
    ax = Axis(pos; aspect=DataAspect(), backgroundcolor=BACKGROUND, kwargs...)
    hidedecorations!(ax)
    hidespines!(ax)
    return ax
end

function axis3d(fig, pos; azimuth=1.25π, elevation=0.4)
    ax = Axis3(pos; aspect=:data, azimuth, elevation, backgroundcolor=BACKGROUND, perspectiveness=0.25)
    hidedecorations!(ax)
    hidespines!(ax)
    return ax
end

earth(l, a) = [cos(a)*cos(l), cos(a)*sin(l), sin(a)]
mercator(l, y) = [cos(l) / cosh(y), sin(l) / cosh(y), tanh(y)]
ellipsoid(a, b) = [2cos(b)*sin(a), 1.3sin(b)*sin(a), 0.8cos(a)]

PLOTS["indicatrix"] = function ()
    @variables lon lat y
    fig = Figure(size=(1300, 450), backgroundcolor=BACKGROUND)
    equirectangular = Manifold((lon, lat), earth; ranges=(range(-π, π, 15), range(-1.1, 1.1, 7)))
    ax1 = axis2d(fig, fig[1, 1])
    plot_indicatrix!(ax1, equirectangular, radius=0.09, color=ACCENT)
    ax2 = axis2d(fig, fig[1, 2])
    merc = Manifold((lon, y), mercator; ranges=(range(-π, π, 13), range(-1.5, 1.5, 9)))
    plot_indicatrix!(ax2, merc, radius=0.08, color=WARM)
    return fig
end

PLOTS["poincare"] = function ()
    @variables x y
    disk = Manifold((x, y), Tensor([4/(1 - x^2 - y^2)^2 0; 0 4/(1 - x^2 - y^2)^2], :co, :co);
        ranges=(range(-1, 1, 15), range(-1, 1, 15)))
    fig = Figure(size=(1300, 650), backgroundcolor=BACKGROUND)
    rim = [Point2f(cos(t), sin(t)) for t in range(0, 2π, 200)]

    ax1 = axis2d(fig, fig[1, 1])
    lines!(ax1, rim, color=MUTED, linewidth=2)
    # Circles of the same hyperbolic radius shrink toward the edge, which is infinitely far away
    plot_indicatrix!(ax1, disk, radius=0.2, color=ACCENT, keep=p -> p[1]^2 + p[2]^2 < 0.93)

    ax2 = axis2d(fig, fig[1, 2])
    lines!(ax2, rim, color=MUTED, linewidth=2)
    fan = geodesic_fan(disk, [0.45, 0.0], range(0.0, 5.0, 100); directions=120)
    for trajectory in fan[1:5:end]
        plot_path!(ax2, disk, trajectory, color=MUTED, linewidth=1.5)
    end
    plot_wavefronts!(ax2, disk, fan, every=14)
    return fig
end

PLOTS["wavefronts"] = function ()
    fig = Figure(size=(1400, 600), backgroundcolor=BACKGROUND)
    T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))
    ax1 = axis3d(fig, fig[1, 1], elevation=0.8)
    plot_surface!(ax1, T, colormap=[SURFACE, SURFACE], alpha=0.35)
    fan = geodesic_fan(T, [π/2, 0.0], range(0.0, 5.5, 111); directions=5000)
    plot_wavefronts!(ax1, T, fan, every=22, linewidth=3)

    K = klein_bottle()
    ax2 = axis3d(fig, fig[1, 2], azimuth=1.3π, elevation=0.5)
    plot_surface!(ax2, K, colormap=[SURFACE, SURFACE], alpha=0.35)
    fan = geodesic_fan(K, [π/2, 3π/2], range(0.0, 4.5, 91); directions=500)
    plot_wavefronts!(ax2, K, fan, every=18, linewidth=3)
    return fig
end

PLOTS["curvature_lines"] = function ()
    fig = Figure(size=(1400, 600), backgroundcolor=BACKGROUND)
    T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))
    ax1 = axis3d(fig, fig[1, 1], elevation=0.7)
    plot_surface!(ax1, T, colormap=[SURFACE, SURFACE])
    # The smaller curvature acts around the tube, and the larger one along it
    for θ0 in range(0.3, 2π, 11)[1:end-1]
        plot_curvature_lines!(ax1, T, 1; seeds=[[θ0, 0.3]], length=20.0, color=WARM, linewidth=3)
    end
    for φ0 in range(0.3, 2π, 17)[1:end-1]
        plot_curvature_lines!(ax1, T, 2; seeds=[[0.3, φ0]], length=7.0, color=ACCENT, linewidth=3)
    end

    # A monkey saddle has an umbilic at the origin, where the lines of curvature fan out in three directions
    monkey(a, b) = [a, b, (a^3 - 3a*b^2) / 3]
    E = Manifold((x, y), monkey; ranges=(range(-1.3, 1.3, 90), range(-1.3, 1.3, 90)))
    ax2 = axis3d(fig, fig[1, 2], elevation=1.3)
    plot_surface!(ax2, E, colormap=[SURFACE, SURFACE])
    seeds = [[r*cos(t + o), r*sin(t + o)] for (r, o) in ((0.95, 0.0), (0.5, π/12)) for t in range(0, 2π, 13)[1:end-1]]
    plot_curvature_lines!(ax2, E, 1; seeds, length=1.3, color=WARM, linewidth=3)
    plot_curvature_lines!(ax2, E, 2; seeds, length=1.3, color=ACCENT, linewidth=3)
    return fig
end

PLOTS["embedding_diagram"] = function ()
    @variables r
    m = 1.0
    g = Tensor([1 / (1 - 2m / r) 0; 0 r^2], :co, :co)
    M = Manifold((r, φ), g; ranges=(range(2.0001, 9, 120), range(0, 2π, 120)))
    S = embed_revolution(M)
    fig, ax = scene3d(elevation=0.5)
    plot_surface!(ax, S, colormap=[SURFACE, ACCENT])
    # A particle falling in with enough angular momentum is deflected and flies back out
    trajectory = solve_geodesic(S, [8.5, 0.0], [-0.5, 0.058], range(0.0, 40.0, 1600))
    inside = findall(p -> 2.03 < p[1] < 8.9, trajectory.positions)
    plot_path!(ax, S, t -> trajectory.solution(t)[1:2], trajectory.times[inside], color=WARM, linewidth=4)
    return fig
end

PLOTS["lightcones"] = function ()
    @variables t r v
    m = 1.0
    fig = Figure(size=(1300, 650), backgroundcolor=BACKGROUND)

    # Static coordinates: the cones close up toward the horizon at r = 2m
    static = Manifold((r, t), Tensor([1 / (1 - 2m / r) 0; 0 -(1 - 2m / r)], :co, :co);
        ranges=(range(2.2, 5.2, 7), range(0, 6, 7)))
    ax1 = axis2d(fig, fig[1, 1])
    plot_lightcones!(ax1, static, scale=0.3, color=ACCENT)
    lines!(ax1, [Point2f(2, -0.3), Point2f(2, 6.3)], color=WARM, linewidth=3)
    text!(ax1, 2.0, 6.5, text="horizon r = 2m", color=WARM, align=(:left, :bottom), offset=(-4, 0), fontsize=18)

    # Ingoing Eddington-Finkelstein coordinates: the cones tip over, and inside the horizon everything falls
    ef = Manifold((r, v), Tensor([0 1; 1 -(1 - 2m / r)], :co, :co);
        ranges=(range(0.5, 5.0, 10), range(0, 6, 7)))
    ax2 = axis2d(fig, fig[1, 2])
    plot_lightcones!(ax2, ef, scale=0.3, color=ACCENT)
    lines!(ax2, [Point2f(2, -0.3), Point2f(2, 6.3)], color=WARM, linewidth=3)
    text!(ax2, 2.0, 6.5, text="horizon r = 2m", color=WARM, align=(:left, :bottom), offset=(-4, 0), fontsize=18)
    return fig
end


# Physics examples

function axis_labeled(fig, pos; kwargs...)
    return Axis(pos; backgroundcolor=BACKGROUND, xgridvisible=false, ygridvisible=false,
        xlabelcolor=MUTED, ylabelcolor=MUTED, xticklabelcolor=MUTED, yticklabelcolor=MUTED,
        topspinevisible=false, rightspinevisible=false, leftspinecolor=MUTED, bottomspinecolor=MUTED,
        xtickcolor=MUTED, ytickcolor=MUTED, kwargs...)
end

PLOTS["spherical_pendulum"] = function ()
    E = 0.0
    g = Tensor([E - cos(θ) 0; 0 (E - cos(θ))*sin(θ)^2], :co, :co)
    M = Manifold((θ, φ), g; ranges=(range(π/2 + 0.01, π - 0.01, 60), range(0, 2π, 100)), embedding=sphere)
    fig, ax = scene3d(size=(800, 700), elevation=-1.5)
    plot_surface!(ax, M, colormap=[SURFACE, SURFACE])
    trajectory = solve_geodesic(M, [2.4, 0.0], [0.0, 1.2], range(0.0, 60.0, 3000))
    plot_path!(ax, M, trajectory, color=WARM, linewidth=3)
    return fig
end

PLOTS["pendulum_phase"] = function ()
    @variables t s
    V = -cos(θ)
    Pend = Manifold((θ, t, s), Tensor([1 0 0; 0 -2V 1; 0 1 0], :co, :co))
    fig = Figure(size=(1100, 600), backgroundcolor=BACKGROUND)
    ax = axis_labeled(fig, fig[1, 1], xlabel="θ", ylabel="dθ/dt")
    for ω in 0.4:0.4:2.4, T in (16.0, -16.0)
        trajectory = solve_geodesic(Pend, [0.0, 0.0, 0.0], [ω, 1.0, -1 - ω^2 / 2], range(0.0, T, 800))
        points = [Point2f(p[1], v[1]) for (p, v) in zip(trajectory.positions, trajectory.velocities)]
        lines!(ax, points, color=ω ≈ 2 ? WARM : ACCENT, linewidth=2.5)
        lines!(ax, [Point2f(-p[1], -p[2]) for p in points], color=ω ≈ 2 ? WARM : ACCENT, linewidth=2.5)
    end
    xlims!(ax, -2π, 2π)
    return fig
end

PLOTS["schwarzschild_orbits"] = function ()
    @variables t r
    m = 1.0
    f = 1 - 2m / r
    Sch = Manifold((t, r, φ), Tensor([-f 0 0; 0 1/f 0; 0 0 r^2], :co, :co))
    xy(p) = Point2f(p[2]*cos(p[3]), p[2]*sin(p[3]))
    disk(radius) = [Point2f(radius*cos(a), radius*sin(a)) for a in range(0, 2π, 200)]
    fig = Figure(size=(1500, 700), backgroundcolor=BACKGROUND)

    ax1 = axis2d(fig, fig[1, 1])
    r0 = 20.0
    φdot = 0.88 * sqrt(m / r0^3)
    tdot = sqrt((1 + r0^2 * φdot^2) / (1 - 2m / r0))
    orbit = solve_geodesic(Sch, [0.0, r0, 0.0], [tdot, 0.0, φdot], range(0.0, 2000.0, 8000))
    lines!(ax1, xy.(orbit.positions), color=WARM, linewidth=2)
    poly!(ax1, disk(2m), color=:black, strokecolor=MUTED, strokewidth=2)

    ax2 = axis2d(fig, fig[1, 2])
    for b in (3.0, 4.5, 5.1, 5.3, 6.0, 8.0, 12.0)
        R = 40.0
        ro, φo = sqrt(R^2 + b^2), atan(b, -R)
        vr, vφ = cos(φo), -sin(φo) / ro
        td = sqrt((vr^2 / (1 - 2m/ro) + ro^2 * vφ^2) / (1 - 2m/ro))
        photon = solve_geodesic(Sch, [0.0, ro, φo], [td, vr, vφ], range(0.0, 220.0, 5000))
        lines!(ax2, [xy(p) for p in photon.positions if 2.02 < p[2] < 120], color=b < 3√3 ? WARM : ACCENT, linewidth=2)
    end
    poly!(ax2, disk(2m), color=:black, strokecolor=MUTED, strokewidth=2)
    lines!(ax2, disk(3m), color=MUTED, linestyle=:dash)
    xlims!(ax2, -30, 30); ylims!(ax2, -15, 15)
    return fig
end

PLOTS["wormhole"] = function ()
    @variables l
    b = 1.0
    W = Manifold((l, φ), Tensor([1 0; 0 b^2 + l^2], :co, :co); ranges=(range(-3.5, 3.5, 140), range(0, 2π, 100)))
    S = embed_revolution(W)
    fig, ax = scene3d(size=(900, 700), azimuth=0.0, elevation=0.5)
    plot_surface!(ax, S, colormap=[SURFACE, SURFACE], alpha=0.45)
    l0 = -3.0
    for (α, color) in zip((0.0, 0.12, 0.24, 0.32, 0.4, 0.5), Makie.wong_colors())
        trajectory = solve_geodesic(S, [l0, 0.0], [cos(α), sin(α) / sqrt(b^2 + l0^2)], range(0.0, 7.0, 400))
        plot_path!(ax, S, trajectory, color=color, linewidth=3)
    end
    return fig
end

# The ring of test particles in a passing gravitational wave, in the particles' own proper distances
gw_metrics(h) = (
    Tensor([-1 0 0; 0 1 + h*cos(t) 0; 0 0 1 - h*cos(t)], :co, :co),
    Tensor([-1 0 0; 0 1 h*cos(t); 0 h*cos(t) 1], :co, :co),
)

PLOTS["gravitational_waves"] = function ()
    @variables t
    ring = [[cos(a), sin(a)] for a in range(0, 2π, 25)[1:end-1]]
    fig = Figure(size=(1400, 700), backgroundcolor=BACKGROUND)
    for (row, g) in enumerate(gw_metrics(0.6)), (col, τ) in enumerate(range(0, 3π/2, 4))
        ax = axis2d(fig, fig[row, col])
        G = lambdify(g, (t,))((τ,))[2:3, 2:3]
        points = [Point2f(sqrt(Symmetric(G)) * p) for p in ring]
        color = row == 1 ? ACCENT : WARM
        lines!(ax, [Point2f(cos(a), sin(a)) for a in range(0, 2π, 100)], color=MUTED, linestyle=:dash)
        lines!(ax, push!(copy(points), points[1]), color=color, linewidth=3)
        scatter!(ax, points, color=color, markersize=10)
        xlims!(ax, -1.6, 1.6); ylims!(ax, -1.6, 1.6)
    end
    return fig
end

# Contours

PLOTS["contours_flat"] = function ()
    @variables a b
    F = Manifold((a, b); ranges=(range(-π, π, 120), range(-π, π, 120)))
    f = sin(a) * cos(b)
    fig = Figure(size=(800, 800), backgroundcolor=BACKGROUND)
    ax = axis2d(fig, fig[1, 1])
    plot_scalar!(ax, F, f, colormap=FIELD_SHADE)
    plot_contours!(ax, F, f, levels=13, colormap=[ACCENT, RGBf(0.95, 0.97, 1.0)], linewidth=3)
    return fig
end

PLOTS["contours_sphere"] = function ()
    M = Manifold((θ, φ), sphere; ranges=(range(0.01, π - 0.01, 120), range(0, 2π, 240)))
    f = sin(θ)^2 * cos(φ)
    fig, ax = scene3d(size=(800, 700), azimuth=0.0, elevation=0.5)
    plot_scalar!(ax, M, f, colormap=FIELD_SHADE)
    plot_contours!(ax, M, f, levels=13, colormap=[ACCENT, RGBf(0.95, 0.97, 1.0)], linewidth=3)
    return fig
end

# Covectors

const FIELD_SHADE = [RGBf(0.10, 0.11, 0.17), RGBf(0.42, 0.46, 0.62)]

PLOTS["covectors_polar"] = function ()
    @variables r t
    polar(a, b) = [a*cos(b), a*sin(b)]
    P = Manifold((r, t), polar)
    # Rings of points, with the number on a ring proportional to its radius, in multiples of 4 so that there are points on the axes
    points = [[r, 2π * k / n] for r in 0.5:0.5:2.5 for n in (4 * ceil(Int, 3r),) for k in 0:n-1]
    fig = Figure(size=(800, 800), backgroundcolor=BACKGROUND)
    ax = axis2d(fig, fig[1, 1])
    plot_covectors!(ax, P, points, fill(Tensor([1, 0]'), length(points)), colormap=[WARM, WARM], linewidth=3)
    plot_covectors!(ax, P, points, fill(Tensor([0, 1]'), length(points)), colormap=[ACCENT, ACCENT], linewidth=3)
    return fig
end

PLOTS["covectors_flat"] = function ()
    @variables a b
    F = Manifold((a, b); ranges=(range(-2, 2, 40), range(-2, 2, 40)))
    f = a^2 - b^2
    df = (PartialDerivative((a, b))[:i] * f).tensor
    fig = Figure(size=(800, 800), backgroundcolor=BACKGROUND)
    ax = axis2d(fig, fig[1, 1])
    plot_scalar!(ax, F, f, colormap=FIELD_SHADE)
    # An odd number of points each way, so that there are points on both axes
    G = Manifold((a, b); ranges=(range(-1.5, 1.5, 7), range(-1.5, 1.5, 7)))
    plot_covectors!(ax, G, df, linewidth=2.5)
    return fig
end

PLOTS["covectors_sphere"] = function ()
    M = Manifold((θ, φ), sphere; ranges=(range(0.1, π - 0.1, 60), range(0, 2π, 90)))
    g = sin(θ)^2 * cos(φ)
    dg = (PartialDerivative((θ, φ))[:i] * g).tensor
    fig, ax = scene3d(size=(800, 700), azimuth=0.0, elevation=0.5)
    plot_scalar!(ax, M, g, colormap=FIELD_SHADE)
    N = Manifold((θ, φ), sphere; ranges=(range(0.5, π - 0.5, 9), range(0, 2π, 17)[1:end-1]))
    plot_covectors!(ax, N, dg, size=0.7, linewidth=2.5)
    return fig
end

PLOTS["covectors_basis"] = function ()
    M = Manifold((θ, φ), sphere; ranges=(range(0.1, π - 0.1, 60), range(0, 2π, 90)))
    fig, ax = scene3d(size=(800, 700), azimuth=0.0, elevation=0.5)
    plot_surface!(ax, M, colormap=[SURFACE, SURFACE])
    points = [[a, b] for a in range(0.5, π - 0.5, 9) for b in range(0, 2π, 17)[1:end-1]]
    plot_covectors!(ax, M, points, fill(Tensor([1.0, 0.0]'), length(points)), size=0.5, colormap=[WARM, WARM], linewidth=2.5)
    plot_covectors!(ax, M, points, fill(Tensor([0.0, 1.0]'), length(points)), size=0.5, colormap=[ACCENT, ACCENT], linewidth=2.5)
    return fig
end

# The banner at the top of the docs home page, written to docs/src/assets/banner.jpg on the site's own background

const SITE_BACKGROUND = RGBf(14/255, 15/255, 19/255)

PLOTS["banner"] = function ()
    # One function on a torus, drawn twice: its contours, which are the level lines of its differential as a covector and
    # need no metric, and its gradient as a vector, which needs the inverse metric
    modified_torus(a, b) = [(2.5 + cos(a))*cos(b), (2.5 + cos(a))*sin(b), sin(a)]

    f = cos(θ) * sin(φ)
    M = Manifold((θ, φ), modified_torus; ranges=(range(0, 2π, 120), range(0, 2π, 240)))
    ∂ = PartialDerivative((θ, φ))
    df = (∂[:i] * f).tensor
    gradf = Tensor(inverse_metric(M).data * df.data)

    fig = Figure(size=(1436, 680), backgroundcolor=SITE_BACKGROUND)
    ax = Axis3(fig[1, 1]; aspect=:data, azimuth=1.25π, elevation=0.15π, perspectiveness=0.2, backgroundcolor=SITE_BACKGROUND)
    hidedecorations!(ax)
    hidespines!(ax)
    plot_scalar!(ax, M, f, colormap=[RGBf(0.08, 0.09, 0.14), RGBf(0.30, 0.33, 0.48)])

    # The contours of f, and the arrows of its gradient, which cross them at right angles
    plot_contours!(ax, M, f, levels=16, linewidth=1.5, colormap=[ACCENT, RGBf(0.85, 0.92, 1.0)])
    # The arrows all have the same length, since the torus is large and the gradient is small, and are colored by the
    # size of the gradient, with the colorrange centered on zero so that they use the brighter half of the colormap
    arrows = Manifold((θ, φ), modified_torus; ranges=(range(0, 2π, 25)[1:end-1], range(0, 2π, 55)[1:end-1]))
    plot_vectors!(ax, arrows, gradf, normalize=true, lengthscale=0.2, colormap=:magma,
        shaftradius=0.05, tipradius=0.1)
    return fig
end

# Animations, written as mp4 files next to the images
ANIMATIONS = Dict{String, Function}()

ANIMATIONS["wavefront_anim"] = function (path)
    T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))
    fig, ax = scene3d(size=(700, 560), elevation=0.8)
    plot_surface!(ax, T, colormap=[SURFACE, SURFACE], alpha=0.4)
    fan = geodesic_fan(T, [π/2, 0.0], range(0.0, 6.0, 121); directions=5000)
    front(k) = begin
        points = [Point3f(T.embedding(f.positions[k]...)) for f in fan]
        push!(points, points[1])
    end
    current = Observable(front(2))
    lines!(ax, current, color=WARM, linewidth=4)
    record(fig, path, 2:length(fan[1].times); framerate=30) do k
        current[] = front(k)
        ax.azimuth[] = 1.25π + 0.3 * sin(2π * k / length(fan[1].times))
    end
end

ANIMATIONS["gw_anim"] = function (path)
    @variables t
    ring = [[cos(a), sin(a)] for a in range(0, 2π, 33)[1:end-1]]
    fig = Figure(size=(1000, 500), backgroundcolor=BACKGROUND)
    shapes = Observable[]
    for (col, (g, color)) in enumerate(zip(gw_metrics(0.5), (ACCENT, WARM)))
        ax = axis2d(fig, fig[1, col])
        lines!(ax, [Point2f(cos(a), sin(a)) for a in range(0, 2π, 100)], color=MUTED, linestyle=:dash)
        points = Observable(Point2f.(ring))
        lines!(ax, @lift(push!(copy($points), $points[1])), color=color, linewidth=3)
        scatter!(ax, points, color=color, markersize=10)
        xlims!(ax, -1.5, 1.5); ylims!(ax, -1.5, 1.5)
        push!(shapes, points)
    end
    G = [lambdify(g, (t,)) for g in gw_metrics(0.5)]
    record(fig, path, 1:120; framerate=30) do k
        τ = 4π * k / 120
        for (points, Gi) in zip(shapes, G)
            S = sqrt(Symmetric(Gi((τ,))[2:3, 2:3]))
            points[] = [Point2f(S * p) for p in ring]
        end
    end
end

# Crops the empty margin off a rendered image, keeping a little padding, so the plots fill the space they are shown in.
# The padding is a fraction of the larger side of the content, or of its height above and below with vpad
function trim(img; pad=0.04, vpad=nothing, background=BACKGROUND)
    differs = [norm((Float64(c.r) - background.r, Float64(c.g) - background.g, Float64(c.b) - background.b)) > 0.02 for c in img]
    rows, cols = findall(vec(any(differs, dims=2))), findall(vec(any(differs, dims=1)))
    isempty(rows) && return img
    px = round(Int, pad * max(length(rows), length(cols)))
    py = vpad === nothing ? px : round(Int, vpad * length(rows))
    r = max(first(rows) - py, 1):min(last(rows) + py, size(img, 1))
    c = max(first(cols) - px, 1):min(last(cols) + px, size(img, 2))
    return img[r, c]
end

"""
Regenerates every plot on the docs site, in one consistent style

    julia --project=docs/scripts docs/scripts/make_plots.jl            # every plot
    julia --project=docs/scripts docs/scripts/make_plots.jl surface    # just the named ones

Each plot mirrors the docs example it illustrates, so the images and the code stay in step. The
images are written to docs/src/assets/learn, which is where the docs pages import them from.
"""

function main()
    names = isempty(ARGS) ? sort([collect(keys(PLOTS)); collect(keys(ANIMATIONS))]) : ARGS
    mkpath(OUT)
    for name in names
        if haskey(ANIMATIONS, name)
            ANIMATIONS[name](joinpath(OUT, "$name.mp4"))
            println("wrote $name.mp4")
        elseif haskey(PLOTS, name)
            image = colorbuffer(PLOTS[name](); px_per_unit=2)
            if name == "banner"
                # The banner is cropped to the torus, with room above and below for the fade of the page's hero, and goes
                # next to the other assets of the site
                save(joinpath(OUT, "..", "banner.jpg"), trim(image; pad=0.05, vpad=0.22, background=SITE_BACKGROUND))
            else
                save(joinpath(OUT, "$name.png"), trim(image))
            end
            println("wrote $(name == "banner" ? "banner.jpg" : "$name.png")")
        else
            error("No plot named $name. The plots are $(join(sort([collect(keys(PLOTS)); collect(keys(ANIMATIONS))]), ", "))")
        end
    end
end

if abspath(PROGRAM_FILE) == (@__FILE__)
    main()
end
