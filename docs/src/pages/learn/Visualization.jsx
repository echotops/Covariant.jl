import CodeBlock from '../../components/Code/CodeBlock';
import PageNav from '../../components/PageNav/PageNav';
import Ref from '../../components/Ref/Ref';
import { refLinks } from '../../data/nav';
import surface from '../../assets/learn/surface.png';
import path from '../../assets/learn/path.png';
import scalarfield from '../../assets/learn/scalarfield.png';
import vectorfield from '../../assets/learn/vectorfield.png';

export default function Visualization() {
    return (
        <>
            <h1 className="learn-title">Visualization</h1>
            <h2 className="learn-heading" id="setup">Setup</h2>
            <p className="learn-body">
                Plotting with Covariant can be accomplished with GLMakie in <code>Makie.jl</code>.
                Everything is plotted on a <Ref to={refLinks.Manifold}>Manifold</Ref>, which holds the
                coordinates, the range to plot each coordinate over, and the embedding into 3 dimensions. Given an
                embedding, the metric and the tangent basis vectors are found from it automatically, by differentiating
                it symbolically, so the same object also gives curvature and drives the solver. It is given once and
                reused by every plotting function
            </p>
            <CodeBlock lang="julia"
code={`fig = Figure()
ax3 = Axis3(fig[1,1])
# Unit sphere embedding in 3D
embedding(u, v) = [
    cos(v)*sin(u),
    sin(v)*sin(u),
    cos(u)
]
# Coordinates and their ranges
@variables θ, φ
θs = range(0, π, 50)
φs = range(0, 2π, 50)
M = Manifold((θ, φ), embedding; ranges=(θs, φs))`}
            />
            <h2 className="learn-heading" id="surfaces">Surfaces</h2>
            <p className="learn-body">
                Surfaces can be plotted with <Ref to={refLinks['plot_surface!']}>plot_surface!</Ref>
            </p>
            <CodeBlock lang="julia"
code={`plot_surface!(ax3, M)`} 
img={surface}
            />
            <h2 className="learn-heading" id="paths">Paths</h2>
            <p className="learn-body">
                Paths are defined as parametrics and then plotted with <Ref to={refLinks['plot_path!']}>plot_path!</Ref>
            </p>
            <CodeBlock lang="julia"
code={`λ(t) = [t - π/2, t^3 - 3t + π/2]
times = range(0, 1.0, 50)
plot_path!(ax3, M, λ, times)`}
img={path}
            />
            <h2 className="learn-heading" id="scalar-fields">Scalar Fields</h2>
            <p className="learn-body">
                Scalar functions of the <code>@variables</code> can be plotted with <Ref to={refLinks['plot_scalar!']}>plot_scalar!</Ref>
            </p>
            <CodeBlock lang="julia"
code={`R = ricci_scalar(M)
plot_scalar!(ax3, M, R)`}
img={scalarfield}
            />
            <h2 className="learn-heading" id="vector-fields">Vector Fields</h2>
            <p className="learn-body">
                Vector functions of the <code>@variables</code> can be plotted with <Ref to={refLinks['plot_vectors!']}>plot_vectors!</Ref>
            </p>
            <CodeBlock lang="julia"
code={`X = Tensor([sin(θ), cos(φ)])
plot_vectors!(ax3, M, X, normalize=true, lengthscale=0.09, colormap=:magma)`}
img={vectorfield}
            />
            <p className="learn-body">
                Each of these functions also accepts standard GLMakie styling keywords like
                <code>colormap</code> and <code>colorrange</code> — see the <Ref to="/reference/surfaces-and-paths">Reference</Ref> for
                the full list.
            </p>
            <PageNav prev="Symbolic" next="Solver" />
        </>
    );
}