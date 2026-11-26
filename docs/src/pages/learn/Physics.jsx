import CodeBlock from '../../components/Code/CodeBlock';
import PageNav from '../../components/PageNav/PageNav';
import Ref from '../../components/Ref/Ref';
import { refLinks } from '../../data/nav';
import spherical_pendulum from '../../assets/learn/spherical_pendulum.png';
import pendulum_phase from '../../assets/learn/pendulum_phase.png';
import schwarzschild_orbits from '../../assets/learn/schwarzschild_orbits.png';
import wormhole from '../../assets/learn/wormhole.png';
import gravitational_waves from '../../assets/learn/gravitational_waves.png';
import gw_anim from '../../assets/learn/gw_anim.mp4';

export default function Physics() {
    return (
        <>
            <h1 className="learn-title">Physics</h1>
            <p className="learn-body">
                Geodesics are not only paths on surfaces. A particle moving freely, a pendulum, and a ray of light
                are all geodesics of some metric, and once the metric is written down, the
                <Ref to="/learn/solver"> solver</Ref> follows them. The examples below start from a metric and need
                no embedding, unless they draw the result on a surface.
            </p>

            <h2 className="learn-heading" id="pendulums">Pendulums</h2>
            <p className="learn-body">
                The phase space of a pendulum is not a Riemannian manifold, and its motion follows the level curves
                of the energy, not geodesics. The way to a geodesic is through a different space. At a fixed
                energy <code>E</code>, a particle moving under a potential <code>V</code> follows the geodesics of
                the Jacobi metric, <code>(E − V)</code> times the ordinary metric of its configuration space. A
                spherical pendulum lives on a sphere, with <code>V</code> the height of the bob, so its motion is a
                geodesic on a sphere whose metric is stretched by the height. The bob can only be where
                <code> E &gt; V</code>, which here is below the equator.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`@variables θ φ
sphere(a, b) = [sin(a)*cos(b), sin(a)*sin(b), cos(a)]

# Jacobi metric at energy E = 0, in the region below the equator where the bob can be
E = 0.0
g = Tensor([E - cos(θ) 0; 0 (E - cos(θ))*sin(θ)^2], :co, :co)
M = Manifold((θ, φ), g; ranges=(range(π/2 + 0.01, π - 0.01, 60), range(0, 2π, 100)), embedding=sphere)

trajectory = solve_geodesic(M, [2.4, 0.0], [0.0, 1.2], range(0.0, 60.0, 3000))

fig = Figure()
ax = Axis3(fig[1, 1], aspect=:data, elevation=-1.5)
plot_surface!(ax, M)
plot_path!(ax, M, trajectory, color=:orange)`}
                img={spherical_pendulum}
            />
            <p className="learn-body">
                A single pendulum swings on a circle, which has only one dimension, so there are no geodesics to
                see. Another way is to add two coordinates, a time <code>t</code> and a variable <code>s</code>, and
                put the potential into a Lorentzian metric. The motion of a particle in a potential is then a null
                geodesic of the metric <Ref to={refLinks.Manifold}>Manifold</Ref> below, with its time as the affine
                parameter, so the same solver gives the phase portrait. This is the Eisenhart lift, and it works
                for any potential. A null geodesic needs <code>g(v, v) = 0</code>, which fixes the last component
                of the velocity from the other two.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`@variables θ t s
V = -cos(θ)    # a pendulum with unit mass, length and gravity
Pend = Manifold((θ, t, s), Tensor([1 0 0; 0 -2V 1; 0 1 0], :co, :co))

# Start at the bottom with angular velocity ω. Taking dt/dτ = 1 makes the parameter the time
ω = 1.0
trajectory = solve_geodesic(Pend, [0.0, 0.0, 0.0], [ω, 1.0, -1 - ω^2 / 2], range(0.0, 10.0, 200))

# The energy of a pendulum is conserved along it
energy(x, v) = v[1]^2 / 2 - cos(x[1])
energy(trajectory.positions[1], trajectory.velocities[1]), energy(trajectory.positions[end], trajectory.velocities[end])`}
                result={`(-0.5, -0.4999999999972233)`}
            />
            <CodeBlock lang="julia" inset={60}
                code={`# The phase portrait: the angle against its rate of change, for different initial speeds
fig = Figure()
ax = Axis(fig[1, 1], xlabel="θ", ylabel="dθ/dt")
for ω in 0.4:0.4:2.4, T in (16.0, -16.0)
    trajectory = solve_geodesic(Pend, [0.0, 0.0, 0.0], [ω, 1.0, -1 - ω^2 / 2], range(0.0, T, 800))
    points = [Point2f(p[1], v[1]) for (p, v) in zip(trajectory.positions, trajectory.velocities)]
    lines!(ax, points, color=ω ≈ 2 ? :orange : :royalblue)
    lines!(ax, [Point2f(-p[1], -p[2]) for p in points], color=ω ≈ 2 ? :orange : :royalblue)
end`}
                img={pendulum_phase}
            />
            <p className="learn-body">
                The closed loops are swings, the waves are full turns, and the orange curve between them, the
                one with just enough energy to reach the top, is the separatrix.
            </p>

            <h2 className="learn-heading" id="general-relativity">General Relativity</h2>
            <p className="learn-body">
                In general relativity free particles follow geodesics of spacetime, timelike ones for particles and null
                ones for light. The Schwarzschild metric of a black hole of mass <code>m</code>, in the plane of an
                orbit, has the coordinates <code>(t, r, φ)</code>. Its geodesics need no special treatment, and
                only the initial velocity must have the right length. For a particle, <code>g(v, v) = −1</code>, which
                gives the time component. The orbit of a planet is not a closed ellipse, but one that
                turns a little further each time round, the precession of the perihelion. For light,
                <code> g(v, v) = 0</code>. Light from far away bends toward the black hole, and rays with an impact
                parameter below <code>3√3 m</code> are captured. Those rays fall to the horizon, where these coordinates break down, so the solver stops there with a warning. The dashed circle is the photon sphere at
                <code> r = 3m</code>, where light can orbit the hole.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`@variables t r φ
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
end`}
                img={schwarzschild_orbits} wide
            />
            <p className="learn-body">
                Space need not close up behind a mass. A wormhole connects two regions, with a throat between
                them. The spatial metric <code>dl² + (b² + l²) dφ²</code> of the simplest one is a surface of
                revolution that <Ref to={refLinks.embed_revolution}>embed_revolution</Ref> draws, with a minimum
                circumference <code>b</code> at the throat. Geodesics that start on one side from a single point
                pass through it if their angular momentum is small, and turn back at the throat if it is large.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`@variables l φ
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
end`}
                img={wormhole}
            />
            <p className="learn-body">
                A gravitational wave stretches space in one direction while it squeezes it in the other. In the
                transverse traceless coordinates of a plane wave of amplitude <code>h</code>, particles at rest
                stay at fixed coordinates, since those are geodesics, and it is the metric that changes. The
                distances between them change with it. At each time, a ring of particles has the shape that the
                metric gives it in its own proper distances, found with the square root of the spatial metric.
                The plus polarization stretches along the axes and the cross polarization along the diagonals. The
                amplitude is exaggerated here so that the change shows.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`@variables t x y
h = 0.6
plus = Tensor([-1 0 0; 0 1 + h*cos(t) 0; 0 0 1 - h*cos(t)], :co, :co)
Wave = Manifold((t, x, y), plus)

# A particle at rest stays where it is, so it is a geodesic
rest = solve_geodesic(Wave, [0.0, 0.7, 0.3], [1.0, 0.0, 0.0], range(0.0, 10.0, 50))
round.(rest.positions[end], digits=6)`}
                result={`3-element Vector{Float64}:
 10.0
  0.7
  0.3`}
            />
            <CodeBlock lang="julia" inset={60}
                code={`# A ring of particles, shown in proper distances at four times in a cycle
ring = [[cos(a), sin(a)] for a in range(0, 2π, 25)[1:end-1]]
G = lambdify(plus, (t,))

fig = Figure()
for (col, τ) in enumerate(range(0, 3π/2, 4))
    ax = Axis(fig[1, col], aspect=DataAspect())
    spatial = G((τ,))[2:3, 2:3]
    points = [Point2f(sqrt(spatial) * p) for p in ring]
    scatter!(ax, points)
end`}
                img={gravitational_waves} wide
            />
            <p className="learn-body">
                The same loop in <code>record</code> makes an animation, with the cross polarization added as a
                second ring that uses the metric with <code>h*cos(t)</code> in the off-diagonal entries.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`cross = Tensor([-1 0 0; 0 1 h*cos(t); 0 h*cos(t) 1], :co, :co)
G = lambdify(cross, (t,))

fig = Figure()
ax = Axis(fig[1, 1], aspect=DataAspect(), limits=(-1.5, 1.5, -1.5, 1.5))
points = Observable(Point2f.(ring))
scatter!(ax, points)

record(fig, "waves.mp4", 1:120; framerate=30) do k
    spatial = G((4π * k / 120,))[2:3, 2:3]
    points[] = [Point2f(sqrt(spatial) * p) for p in ring]
end`}
                video={gw_anim}
            />
            <PageNav prev="Solver" />
        </>
    );
}
