import FunctionDocs from '../../components/Docs/FunctionDocs';
import PageNav from '../../components/PageNav/PageNav';
import CodeBlock from '../../components/Code/CodeBlock';
import Math from '../../components/Math/Math';
import Ref from '../../components/Ref/Ref';
import { refLinks } from '../../data/nav';
import indicatrix from '../../assets/learn/indicatrix.png';
import poincare from '../../assets/learn/poincare.png';
import wavefronts from '../../assets/learn/wavefronts.png';
import curvature_lines from '../../assets/learn/curvature_lines.png';
import lightcones from '../../assets/learn/lightcones.png';
import wavefront_anim from '../../assets/learn/wavefront_anim.mp4';

export default function AdvancedPlots() {
    return (
        <>
            <h1 className="learn-title">Advanced Plots</h1>
            <p className="learn-body">
                These plots draw geometric quantities that are not a function or a path: how a chart distorts
                a surface, how a wave spreads across it, which directions it bends in, and where light can go.
                They need <code>CovariantMakie</code> like the other plotting functions, and take the same
                <Ref to={refLinks.Manifold}>Manifold</Ref> and GLMakie keyword arguments.
            </p>

            <FunctionDocs
                id="plot-indicatrix"
                name="plot_indicatrix!"
                code={`plot_indicatrix!(ax, M; spacing=1, radius=1, keep=Returns(true), kwargs...)`}
                description={<>Draws the unit circles of the metric, Tissot's indicatrix, at the points of a grid. A circle of radius <code>radius</code> on the surface is drawn in the chart's own coordinates, where it appears as an ellipse. Where the chart preserves angles the ellipses are round, and where it preserves area they are all the same size, so the picture shows at a glance how a chart stretches and squeezes space. On an <code>Axis3</code> the circles are drawn on the embedded surface instead.</>}
                args={[
                    ['ax', 'Axis or Axis3', <>The GLMakie axis to plot into. A 2D axis shows the chart, and an <code>Axis3</code> the surface.</>],
                    ['M', 'Manifold', <>The manifold, with a metric and ranges.</>],
                ]}
                kwargs={[
                    ['spacing', 'Int', '1', <>Use every <code>spacing</code>-th grid point of the ranges.</>],
                    ['radius', 'Real', '1', <>The radius of the circles, measured in the metric.</>],
                    ['keep', 'Function', 'Returns(true)', <>A function of a coordinate point that selects where to draw, for leaving out points outside the region of interest.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# A map of the globe by longitude and latitude stretches east-west toward the poles
@variables lon lat
earth(l, a) = [cos(a)*cos(l), cos(a)*sin(l), sin(a)]
E = Manifold((lon, lat), earth; ranges=(range(-π, π, 15), range(-1.1, 1.1, 7)))

fig = Figure()
ax1 = Axis(fig[1, 1], aspect=DataAspect())
plot_indicatrix!(ax1, E, radius=0.09)`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The Mercator map keeps the circles round, which is why it preserves angles
# and so is used for navigation, but they grow toward the poles, so it distorts area
@variables y
mercator(l, y) = [cos(l) / cosh(y), sin(l) / cosh(y), tanh(y)]
Mer = Manifold((lon, y), mercator; ranges=(range(-π, π, 13), range(-1.5, 1.5, 9)))

ax2 = Axis(fig[1, 2], aspect=DataAspect())
plot_indicatrix!(ax2, Mer, radius=0.08, color=:orange)`}
                    img={indicatrix} wide
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The hyperbolic plane has no embedding in 3D, but can be drawn in its chart. Circles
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
plot_wavefronts!(ax2, disk, fan, every=14)`}
                    img={poincare} wide
                />
            </FunctionDocs>

            <FunctionDocs
                id="plot-wavefronts"
                name="plot_wavefronts!"
                code={`plot_wavefronts!(ax, M, fan; every=10, colormap=:viridis, kwargs...)`}
                description={<>Draws the wavefronts of a fan of geodesics, the curves joining the points that every geodesic has reached after the same time. Since a <Ref to={refLinks.geodesic_fan}>geodesic_fan</Ref> has unit speed these are circles of constant distance from the starting point, and on a surface that curves back on itself they fold over and cross where geodesics from different directions meet again. Each is colored by its time.</>}
                args={[
                    ['ax', 'Axis or Axis3', <>The GLMakie axis to plot into.</>],
                    ['M', 'Manifold', <>The manifold the fan was solved on.</>],
                    ['fan', 'Vector{Trajectory}', <>The result of <code>geodesic_fan</code>.</>],
                ]}
                kwargs={[
                    ['every', 'Int', '10', <>Draw a wavefront at every <code>every</code>-th saved time.</>],
                    ['colormap', 'Any', ':viridis', <>The colormap the times are colored with.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# Waves from a point on a torus wrap around the tube, and meet themselves on the far side
@variables θ φ
torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 80), range(0, 2π, 160)))

fig = Figure()
ax1 = Axis3(fig[1, 1])
plot_surface!(ax1, T, alpha=0.35)
fan = geodesic_fan(T, [π/2, 0.0], range(0.0, 5.5, 111); directions=5000)
plot_wavefronts!(ax1, T, fan, every=22, linewidth=3)`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The same on a Klein bottle, which crosses itself in 3D
@variables u v
klein(a, b) = [(2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*cos(a),
               (2 + cos(a/2)*sin(b) - sin(a/2)*sin(2b))*sin(a),
               sin(a/2)*sin(b) + cos(a/2)*sin(2b)]
K = Manifold((u, v), klein; ranges=(range(0, 2π, 120), range(0, 2π, 60)))

ax2 = Axis3(fig[1, 2])
plot_surface!(ax2, K, alpha=0.35)
fan = geodesic_fan(K, [π/2, 3π/2], range(0.0, 4.5, 91); directions=500)
plot_wavefronts!(ax2, K, fan, every=18, linewidth=3)`}
                    img={wavefronts} wide
                />
            </FunctionDocs>

            <FunctionDocs
                id="plot-curvature-lines"
                name="plot_curvature_lines!"
                code={`plot_curvature_lines!(ax, M, which; seeds, length=2.0, steps=300, kwargs...)`}
                description={<>Draws the lines of principal curvature of an embedded surface, the curves that always point along one of the two <Ref to={refLinks.principal_curvatures}>principal directions</Ref>. They cross at right angles everywhere, and show how the surface bends. A line is traced both ways from each seed with a Runge-Kutta step, keeping the direction consistent as the eigenvector's sign is arbitrary, until it has run for <code>length</code> or leaves the ranges. At an umbilic, where the surface bends equally in every direction, the lines are not defined and form a pattern around it.</>}
                args={[
                    ['ax', 'Axis3', <>The GLMakie axis to plot into.</>],
                    ['M', 'Manifold', <>A surface with an embedding into 3D, and ranges.</>],
                    ['which', 'Int', <><code>1</code> for the direction of the smaller principal curvature, <code>2</code> for the larger.</>],
                ]}
                kwargs={[
                    ['seeds', 'Vector', <>Coordinate points to start lines from.</>],
                    ['length', 'Real', '2.0', <>The distance to trace each line for, in the metric.</>],
                    ['steps', 'Int', '300', <>The number of steps along that distance.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# On a torus they are the circles around the tube, and around the ring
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
end`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# A monkey saddle has an umbilic at the origin, where the lines fan out in three directions
monkey(a, b) = [a, b, (a^3 - 3a*b^2) / 3]
@variables x y
Monkey = Manifold((x, y), monkey; ranges=(range(-1.3, 1.3, 90), range(-1.3, 1.3, 90)))

ax2 = Axis3(fig[1, 2], elevation=1.3)
plot_surface!(ax2, Monkey)
seeds = [[r*cos(t + o), r*sin(t + o)] for (r, o) in ((0.95, 0.0), (0.5, π/12)) for t in range(0, 2π, 13)[1:end-1]]
plot_curvature_lines!(ax2, Monkey, 1; seeds, length=1.3, color=:orange, linewidth=3)
plot_curvature_lines!(ax2, Monkey, 2; seeds, length=1.3, linewidth=3)`}
                    img={curvature_lines} wide
                />
            </FunctionDocs>

            <FunctionDocs
                id="plot-lightcones"
                name="plot_lightcones!"
                code={`plot_lightcones!(ax, M; spacing=1, scale=1, timelike=:negative, kwargs...)`}
                description={<>Draws the null directions of a 2-dimensional spacetime, the edges of its light cones, at the points of a grid. At each point the two lines along which <Math>{'g(v, v) = 0'}</Math> are drawn, and the timelike directions between them are shaded. How the cones tilt and narrow from place to place shows where light can go. In the example the orange line marks the Schwarzschild horizon, <Math>{'r = 2m'}</Math>, which is not part of the plot itself. The chart must have a Lorentzian metric, and the first coordinate is usually the horizontal axis, so put time second to have it point up.</>}
                args={[
                    ['ax', 'Axis', <>A 2D GLMakie axis.</>],
                    ['M', 'Manifold{2}', <>A 2-dimensional manifold with a Lorentzian metric and ranges.</>],
                ]}
                kwargs={[
                    ['spacing', 'Int', '1', <>Use every <code>spacing</code>-th grid point of the ranges.</>],
                    ['scale', 'Real', '1', <>The length of the cone's edges, in chart coordinates.</>],
                    ['timelike', 'Symbol', ':negative', <><code>:negative</code> if timelike vectors have <Math>{'g(v, v) < 0'}</Math>, the signature <Math>{'(-, +)'}</Math>, and <code>:positive</code> for <Math>{'(+, -)'}</Math>.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# Outside a black hole of mass m, in Schwarzschild's static coordinates, the cones narrow
# toward the horizon at r = 2m, where light that is going outward stays put
@variables t r v
m = 1.0
static = Manifold((r, t), Tensor([1 / (1 - 2m / r) 0; 0 -(1 - 2m / r)], :co, :co);
    ranges=(range(2.2, 5.2, 7), range(0, 6, 7)))

fig = Figure()
ax1 = Axis(fig[1, 1], aspect=DataAspect())
plot_lightcones!(ax1, static, scale=0.3)`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# In Eddington-Finkelstein coordinates the same spacetime reaches inside the horizon. The cones
# tip over, and inside every future direction points toward smaller r
ef = Manifold((r, v), Tensor([0 1; 1 -(1 - 2m / r)], :co, :co);
    ranges=(range(0.5, 5.0, 10), range(0, 6, 7)))

ax2 = Axis(fig[1, 2], aspect=DataAspect())
plot_lightcones!(ax2, ef, scale=0.3)`}
                    img={lightcones} wide
                />
            </FunctionDocs>

            <h2 id="animations" className="learn-title">Animations</h2>
            <p className="learn-body">
                Nothing special is needed to animate. The plots are GLMakie plots, so Makie's own
                <code> record</code> works on them, with the usual <code>Observable</code>s for the parts that move. Here
                a wavefront spreads across a torus until it overlaps itself.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`# A wavefront expanding across a torus
fan = geodesic_fan(T, [π/2, 0.0], range(0.0, 6.0, 121); directions=5000)
front(k) = push!([Point3f(T.embedding(f.positions[k]...)) for f in fan], Point3f(T.embedding(fan[1].positions[k]...)))

fig = Figure(size=(700, 560))
ax = Axis3(fig[1, 1], aspect=:data, elevation=0.8)
plot_surface!(ax, T, alpha=0.4)
current = Observable(front(2))
lines!(ax, current, color=:orange, linewidth=4)

record(fig, "wavefront.mp4", 2:length(fan[1].times); framerate=30) do k
    current[] = front(k)
end`}
                video={wavefront_anim}
            />

            <PageNav prev="Covector Fields" next="Geodesics" />
        </>
    );
}
