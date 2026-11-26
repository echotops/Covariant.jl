import FunctionDocs from '../../components/Docs/FunctionDocs';
import PageNav from '../../components/PageNav/PageNav';
import CodeBlock from '../../components/Code/CodeBlock';
import Math from '../../components/Math/Math';
import covectors_polar from '../../assets/learn/covectors_polar.png';
import covectors_flat from '../../assets/learn/covectors_flat.png';
import covectors_sphere from '../../assets/learn/covectors_sphere.png';
import covectors_basis from '../../assets/learn/covectors_basis.png';

export default function CovectorFields() {
    return (
        <>
            <h1 className="learn-title">Covector Fields</h1>
            <p className="learn-body">
                A covector is not an arrow. It is a linear function of vectors, and the picture of it is the
                level lines of that function: parallel lines, one unit of its value apart, with the value
                rising across them. A vector then has the value of the number of lines that it crosses. A
                larger covector has closer lines, where a larger vector has a longer arrow, and the lines do not
                need a metric to be drawn. Only turning a covector into an arrow, <Math>{'\\alpha^\\sharp'}</Math>,
                does. At each point <code>plot_covectors!</code> draws three of these lines, with the one through the point
                in the middle. Each follows the direction <Math>{'(-\\alpha_2, \\alpha_1)'}</Math> that the covector
                field sends to zero, point by point, so it bends where the field changes, as the circles of
                constant <Math>{'r'}</Math> do for <Math>{'dr'}</Math> in polar coordinates. The lines are traced in
                the chart and then drawn through the embedding, so on a surface they curve with it and stay
                on it, with no need to transport anything along it. The size of each drawing is a fraction
                of the distance, as drawn, to the nearest other point, so the pictures are as large as the room they
                have, and shrink where the points crowd, as they do toward the poles of a sphere. The lines
                are colored from low to high, which gives the direction in which the covector increases.
            </p>

            <FunctionDocs
                id="covectors"
                name="plot_covectors!"
                code={`plot_covectors!(ax, M, α; spacing=1, size=0.8, lines=3, kwargs...)`}
                description={<>Plots a covector field as stacks of level lines by evaluating it at each point on a subsampled grid of the ranges of <code>M</code>. Each covector is drawn as <code>lines</code> of its level lines, in a cell as large as <code>size</code> times the distance to the nearest other point. The lines are one unit of the covector apart, so a larger covector has closer lines. The covector of median value per drawn length has them a quarter of the cell apart, and the others are farther apart or closer in proportion, between a tenth and a half of the cell, so that the lines stay in their cell. Where the covector is zero nothing is drawn. The field <code>α</code> must be a <Math>{'(0, 1)'}</Math>-tensor whose components are symbolic expressions in the coordinates of <code>M</code>, such as the differential of a function.</>}
                args={[
                    ['ax', 'Axis3 or Axis', <>The GLMakie <code>Axis3</code> for an embedded surface, or <code>Axis</code> for a flat chart.</>],
                    ['M', 'Manifold', <>A 2-dimensional manifold with ranges and, to plot in 3D, an embedding.</>],
                    ['α', 'Tensor', <>A <Math>{'(0, 1)'}</Math>-tensor whose components are symbolic expressions in the coordinates of <code>M</code>.</>],
                ]}
                kwargs={[
                    ['spacing', 'Int', '1', <>Subsampling stride applied to the ranges before evaluation. Increasing this reduces the number of stacks.</>],
                    ['size', 'Number', '0.8', <>The size of the cell each covector is drawn in, as a fraction of the distance to the nearest other point.</>],
                    ['lines', 'Int', '3', <>The number of lines drawn for each covector.</>],
                    ['colormap', 'Any', ':viridis', <>The colormap that colors the lines from low to high.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# The differential of a function on a flat chart. Its lines are along the contours of the function,
# close together where it changes quickly and sparse near its saddle at the origin
@variables u v
f = u^2 - v^2
∂ = PartialDerivative((u, v))
df = (∂[:i] * f).tensor

Fine = Manifold((u, v); ranges=(range(-2, 2, 40), range(-2, 2, 40)))
# An odd number of points each way, so there are points on both axes
F = Manifold((u, v); ranges=(range(-1.5, 1.5, 7), range(-1.5, 1.5, 7)))

fig = Figure()
ax = Axis(fig[1, 1], aspect=DataAspect())
plot_scalar!(ax, Fine, f, colormap=:grays)
plot_covectors!(ax, F, df)`}
                    img={covectors_flat}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# On the sphere. The lines are drawn through the embedding, so they lie on the surface, and the cells
# shrink toward the poles, where the points crowd
g = sin(θ)^2 * cos(φ)
dg = (PartialDerivative((θ, φ))[:i] * g).tensor

N = Manifold((θ, φ), embedding; ranges=(range(0.5, π - 0.5, 9), range(0, 2π, 17)[1:end-1]))
plot_scalar!(ax3, M, g, colormap=:grays)
plot_covectors!(ax3, N, dg, size=0.5)`}
                    img={covectors_sphere}
                />
            </FunctionDocs>

            <FunctionDocs
                id="covectors-positions"
                name="plot_covectors!"
                code={`plot_covectors!(ax, M, positions, αs; size=0.8, lines=3, kwargs...)`}
                description={<>Plots individual covectors at specified positions, the counterpart of the vector form of <code>plot_vectors!</code>. Each covector in <code>αs</code> holds numeric components at the corresponding position. There is no field around it, so its lines are straight in the chart, though on an embedded surface they still curve with the embedding.</>}
                args={[
                    ['ax', 'Axis3 or Axis', <>The GLMakie axis to plot into.</>],
                    ['M', 'Manifold', <>The manifold the covectors are on.</>],
                    ['positions', 'Vector', <>An ordered list of coordinate pairs at which to draw each covector.</>],
                    ['αs', 'Vector{Tensor}', <>An ordered list of <Math>{'(0, 1)'}</Math>-tensors, one per position, giving the covector components in the coordinate basis.</>],
                ]}
                kwargs={[
                    ['size', 'Number', '0.8', <>The size of the cell each covector is drawn in, as a fraction of the distance to the nearest other point.</>],
                    ['lines', 'Int', '3', <>The number of lines drawn for each covector.</>],
                    ['colormap', 'Any', ':viridis', <>The colormap that colors the lines from low to high.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# The plane in polar coordinates, with the embedding into the plane, at rings of points with more
# points on the larger rings. The covector dr has the circles of constant r as its lines, and dθ (blue)
# has the rays, which are farther apart the farther out they are
@variables r t
polar(a, b) = [a*cos(b), a*sin(b)]
P = Manifold((r, t), polar)
points = [[r, 2π * k / n] for r in 0.5:0.5:2.5 for n in (4 * ceil(Int, 3r),) for k in 0:n-1]

fig = Figure()
ax = Axis(fig[1, 1], aspect=DataAspect())
plot_covectors!(ax, P, points, fill(Tensor([1, 0]'), length(points)),
    colormap=[:orange, :orange])
plot_covectors!(ax, P, points, fill(Tensor([0, 1]'), length(points)),
    colormap=[:royalblue, :royalblue])`}
                    img={covectors_polar}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The coordinate covectors dθ (orange) and dφ (blue) form a grid of cells at each point, as large as
# the room they have, so they are narrower toward the poles
points = [[a, b] for a in range(0.5, π - 0.5, 9) for b in range(0, 2π, 17)[1:end-1]]
plot_surface!(ax3, M)
plot_covectors!(ax3, M, points, fill(Tensor([1.0, 0.0]'), length(points)),
    size=0.5, colormap=[:orange, :orange])
plot_covectors!(ax3, M, points, fill(Tensor([0.0, 1.0]'), length(points)),
    size=0.5, colormap=[:royalblue, :royalblue])`}
                    img={covectors_basis}
                />
            </FunctionDocs>

            <PageNav prev="Vector Fields" next="Advanced Plots" />
        </>
    );
}
