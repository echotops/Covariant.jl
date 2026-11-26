import FunctionDocs from '../../components/Docs/FunctionDocs';
import PageNav from '../../components/PageNav/PageNav';
import CodeBlock from '../../components/Code/CodeBlock';
import Math from '../../components/Math/Math';
import scalarfield from '../../assets/learn/scalarfield.png';
import scalar_flat from '../../assets/learn/scalar_flat.png';
import scalar_sphere from '../../assets/learn/scalar_sphere.png';
import torus_curvature from '../../assets/learn/torus_curvature.png';
import contours_flat from '../../assets/learn/contours_flat.png';
import contours_sphere from '../../assets/learn/contours_sphere.png';

export default function ScalarFields() {
    return (
        <>
            <h1 className="learn-title">Scalar Fields</h1>

            <FunctionDocs
                id="plot-scalar"
                name="plot_scalar!"
                code={`plot_scalar!(ax, M, f; kwargs...)`}
                description={<>Plots a symbolic scalar field over a surface by compiling the field to a numeric function and evaluating it at each point of the ranges of <code>M</code>. On a flat chart the values are drawn as a heatmap, and on an embedded surface they color the surface, passed to GLMakie's <code>heatmap!</code> or <code>surface!</code>. Returns the plot, which can be passed to <code>Colorbar</code>. Defaults to the <code>:viridis</code> colormap.</>}
                args={[
                    ['ax', 'Axis3 or Axis', <>The GLMakie <code>Axis3</code> for an embedded surface, or <code>Axis</code> for a flat chart.</>],
                    ['M', 'Manifold', <>The manifold to plot over, with ranges and, to plot in 3D, an embedding.</>],
                    ['f', 'Num', <>A symbolic scalar expression in the coordinates of <code>M</code>.</>],
                ]}
                kwargs={[
                    ['colormap', 'Any', ':viridis', <>The colormap passed to the plot. Any GLMakie colormap is accepted.</>],
                    ['interpolate', 'Bool', 'false', <>Whether to interpolate between heatmap cells. Only used on a flat chart.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# On a flat chart
fig = Figure()
ax = Axis(fig[1, 1])

@variables u v
F = Manifold((u, v); ranges=(range(-π, π, 100), range(-π, π, 100)))
plot_scalar!(ax, F, sin(u) * cos(v))`}
                    img={scalar_flat}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The Ricci scalar on the sphere
fig = Figure()
ax3 = Axis3(fig[1, 1])

@variables θ φ
embedding(u, v) = [cos(v)*sin(u), sin(v)*sin(u), cos(u)]
M = Manifold((θ, φ), embedding;
    ranges=(range(0.01, π, 50), range(0, 2π, 50)), simple=true)

R = ricci_scalar(M)
s = plot_scalar!(ax3, M, R, colormap=:RdBu, colorrange=(0, 2))
Colorbar(fig[1, 2], s)`}
                    img={scalarfield}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# An arbitrary symbolic field on the sphere
plot_scalar!(ax3, M, sin(θ)^2 * cos(φ), colormap=:plasma)`}
                    img={scalar_sphere}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The Gaussian curvature of a torus, found from its embedding alone
fig = Figure()
ax3 = Axis3(fig[1, 1])

@variables θ φ
torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
M = Manifold((θ, φ), torus; ranges=(range(0, 2π, 90), range(0, 2π, 180)))

K = gaussian_curvature(M)
s = plot_scalar!(ax3, M, K, colormap=:RdBu, colorrange=(-1, 1))
Colorbar(fig[1, 2], s)`}
                    img={torus_curvature}
                />
            </FunctionDocs>

            <FunctionDocs
                id="plot-contours"
                name="plot_contours!"
                code={`plot_contours!(ax, M, f; levels=10, colormap=:viridis, kwargs...)`}
                description={<>Plots the contour lines of a symbolic scalar field, the curves along which it is constant. They are found in the chart from the values of <code>f</code> on the ranges of <code>M</code>, and drawn through the embedding on an embedded surface, so they lie on the surface, and as given on a flat chart. They are the global form of the level lines of the covector <Math>{'df'}</Math>, which <code>plot_covectors!</code> draws one point at a time, and like them need no metric. Each line is colored by its level. Returns the plot.</>}
                args={[
                    ['ax', 'Axis3 or Axis', <>The GLMakie <code>Axis3</code> for an embedded surface, or <code>Axis</code> for a flat chart.</>],
                    ['M', 'Manifold', <>The manifold to plot over, with ranges and, to plot in 3D, an embedding. Finer ranges give smoother lines.</>],
                    ['f', 'Num', <>A symbolic scalar expression in the coordinates of <code>M</code>.</>],
                ]}
                kwargs={[
                    ['levels', 'Int or Vector', '10', <>A number of evenly spaced levels between the smallest and largest values of <code>f</code>, or the values of the levels to draw.</>],
                    ['colormap', 'Any', ':viridis', <>The colormap that colors the lines by level.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# On a flat chart, over the field itself
fig = Figure()
ax = Axis(fig[1, 1], aspect=DataAspect())

@variables u v
F = Manifold((u, v); ranges=(range(-π, π, 120), range(-π, π, 120)))
f = sin(u) * cos(v)
plot_scalar!(ax, F, f, colormap=:grays)
plot_contours!(ax, F, f, levels=13, colormap=:viridis)`}
                    img={contours_flat}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# On the sphere, where the contours lie on the surface
fig = Figure()
ax3 = Axis3(fig[1, 1], aspect=:data)

@variables θ φ
embedding(u, v) = [cos(v)*sin(u), sin(v)*sin(u), cos(u)]
M = Manifold((θ, φ), embedding; ranges=(range(0.01, π - 0.01, 120), range(0, 2π, 240)))
f = sin(θ)^2 * cos(φ)
plot_scalar!(ax3, M, f, colormap=:grays)

# Levels can also be given as values
plot_contours!(ax3, M, f, levels=-1:0.2:1, colormap=:viridis)`}
                    img={contours_sphere}
                />
            </FunctionDocs>

            <PageNav prev="Surfaces & Paths" next="Vector Fields" />
        </>
    );
}
