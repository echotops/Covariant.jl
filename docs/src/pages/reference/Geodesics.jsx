import FunctionDocs from '../../components/Docs/FunctionDocs';
import PageNav from '../../components/PageNav/PageNav';
import CodeBlock from '../../components/Code/CodeBlock';
import Math from '../../components/Math/Math';
import Ref from '../../components/Ref/Ref';
import { refLinks } from '../../data/nav';
import geodesic from '../../assets/learn/geodesic.png';
import geodesic_tangents from '../../assets/learn/geodesic_tangents.png';
import torus_geodesics from '../../assets/learn/torus_geodesics.png';

export default function Geodesics() {
    return (
        <>
            <h1 className="learn-title">Geodesics</h1>
            <p className="learn-body">
                Geodesic solving requires <code>CovariantSolver</code>, which provides
                a <code>DifferentialEquations.jl</code> backend.
                The solvers take a <code>Manifold</code>, compile its Christoffel symbols once
                and reuse them on every solve, and work in any number of dimensions. Results come back as
                a <code>Trajectory</code>, which can be passed straight to the plotting functions.
            </p>

            <FunctionDocs
                id="trajectory"
                name="Trajectory"
                code={`Trajectory(times, positions, velocities, vectors, solution)`}
                description={<>A solved path on a manifold, returned by <code>solve_geodesic</code> and <code>solve_parallel_transport</code>. Positions, velocities, and transported vectors are stored as ordinary vectors of coordinate values, so there is no packed state vector to slice. It is accepted by <code>plot_path!</code> and <code>plot_vectors!</code>.</>}
                args={[
                    ['times', 'Vector{Float64}', <>The times the solution was saved at.</>],
                    ['positions', 'Vector{Vector{Float64}}', <>The coordinates of the path at each time.</>],
                    ['velocities', 'Vector{Vector{Float64}} or nothing', <>The velocity of the path at each time, if known.</>],
                    ['vectors', 'Vector{Vector{Float64}} or nothing', <>The parallel-transported vector at each time, for a transport solve.</>],
                    ['solution', 'Any', <>The underlying <code>DifferentialEquations.jl</code> solution, which can be evaluated at any time in the solved interval.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`trajectory = solve_geodesic(M, [π/2, π/6], [0.5, -0.5], range(0.0, 15.0, 250))

trajectory.positions[1]    # [π/2, π/6]
trajectory.velocities[1]   # [0.5, -0.5]`}
                />
            </FunctionDocs>

            <FunctionDocs
                id="solve-geodesic"
                name="solve_geodesic"
                code={`solve_geodesic(M, x0, v0, times; abstol=1e-10, reltol=1e-10)`}
                description={<>Solves the geodesic equation <Math display>{'\\ddot{x}^i = -\\Gamma^i_{jk} \\dot{x}^j \\dot{x}^k'}</Math> for a curve on a manifold, given an initial position and velocity. The Christoffel symbols of <code>M</code> are compiled to a numeric function once, cached on the manifold, and evaluated in place at each step. Returns a <code>Trajectory</code> with positions and velocities.</>}
                args={[
                    ['M', 'Manifold', <>The manifold to solve on, of any dimension.</>],
                    ['x0', 'Vector{Float64}', <>The initial position in coordinate space.</>],
                    ['v0', 'Vector{Float64}', <>The initial velocity in coordinate space.</>],
                    ['times', 'AbstractRange', <>The times to save the solution at.</>],
                ]}
                kwargs={[
                    ['abstol', 'Float64', '1e-10', <>Absolute tolerance passed to the ODE solver.</>],
                    ['reltol', 'Float64', '1e-10', <>Relative tolerance passed to the ODE solver.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`x0 = [π/2, π/6]
v0 = [0.5, -0.5]
times = range(0.0, 15.0, 250)

trajectory = solve_geodesic(M, x0, v0, times)
plot_path!(ax3, M, trajectory, color=:lightblue, linewidth=5)`}
                    img={geodesic}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# Plot tangent vectors along a shorter stretch of the geodesic
trajectory = solve_geodesic(M, x0, v0, range(0.0, 4.4, 110))
plot_path!(ax3, M, trajectory, color=:lightblue, linewidth=3)
plot_vectors!(ax3, M, trajectory, spacing=10,
    normalize=true, lengthscale=0.25, colormap=:viridis)`}
                    img={geodesic_tangents}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# Geodesics in any dimension: flat space in spherical coordinates
@variables r th ph
M3 = Manifold((r, th, ph), Tensor([1 0 0; 0 r^2 0; 0 0 (r*sin(th))^2], :co, :co))
solve_geodesic(M3, [1.0, π/2, 0.0], [0.0, 0.0, 1.0], 0:0.25:1)`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# Geodesics on a torus, from its embedding alone
@variables θ φ
torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))

plot_surface!(ax3, T, alpha=0.45)
for (x0, v0) in [([0.3, 0.0], [1.0, 0.35]), ([1.6, 0.0], [0.7, 0.55])]
    trajectory = solve_geodesic(T, x0, v0, range(0.0, 45.0, 900))
    plot_path!(ax3, T, trajectory, linewidth=3)
end`}
                    img={torus_geodesics}
                />
            </FunctionDocs>

            <FunctionDocs
                id="geodesic-fan"
                name="geodesic_fan"
                code={`geodesic_fan(M, x0, times; directions=64, angles=nothing, kwargs...)`}
                description={<>Solves the geodesics that leave a point in every direction at unit speed, on a surface. The directions are evenly spaced by angle as measured in the metric at <code>x0</code>, so on a curved surface they are not evenly spaced in the coordinates. Velocities have length 1, which makes the time along each geodesic its distance. Returns a vector of <Ref to={refLinks.Trajectory}>Trajectory</Ref>, one per direction, to be drawn with <code>plot_path!</code> or <code>plot_wavefronts!</code>.</>}
                args={[
                    ['M', 'Manifold{2}', <>The surface to solve on.</>],
                    ['x0', 'Vector{Float64}', <>The point the geodesics leave.</>],
                    ['times', 'AbstractVector', <>The times to save at, which are also the distances traveled.</>],
                ]}
                kwargs={[
                    ['directions', 'Int', '64', <>The number of geodesics, spaced evenly by angle around <code>x0</code>.</>],
                    ['angles', 'AbstractVector or nothing', 'nothing', <>Explicit angles in radians, in place of <code>directions</code>.</>],
                    ['abstol, reltol', 'Float64', '1e-10', <>Tolerances passed on to <code>solve_geodesic</code>.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`fan = geodesic_fan(M, [π/2, 0.0], range(0.0, 3.0, 61); directions=24)

# Every geodesic has unit speed
length(fan), hypot(fan[1].velocities[1]...)`}
                    result={`(24, 1.0)`}
                />
            </FunctionDocs>

            <PageNav prev="Advanced Plots" next="Parallel Transport" />
        </>
    );
}
