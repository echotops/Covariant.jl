import FunctionDocs from '../../components/Docs/FunctionDocs';
import PageNav from '../../components/PageNav/PageNav';
import CodeBlock from '../../components/Code/CodeBlock';
import Math from '../../components/Math/Math';
import Ref from '../../components/Ref/Ref';
import { refLinks } from '../../data/nav';
import coordinate_change from '../../assets/learn/coordinate_change.png';
import stereographic from '../../assets/learn/stereographic.png';

export default function CoordinateChanges() {
    return (
        <>
            <h1 className="learn-title">Coordinate Changes</h1>
            <p className="learn-body">
                A tensor is the same geometric object in every chart, and only its components change.
                A coordinate change is given by the new coordinates as functions of the old ones,
                <Math>{'u^i(x^1, ..., x^n)'}</Math>. Contravariant indices transform with the
                Jacobian <Math>{'\\partial u^i / \\partial x^j'}</Math>, covariant indices with its
                inverse, and basis vectors transform the opposite way to components.
            </p>

            <FunctionDocs
                id="transform"
                name="transform"
                code={`transform(A::Tensor, old, new; to=nothing, inverse=nothing, simple=false)`}
                description={<>Transforms the components of a tensor to a new coordinate chart. <code>old</code> are the old coordinate symbols and <code>new</code> are the new coordinates as expressions in them. Each contravariant index of <code>A</code> is multiplied by the Jacobian <Math>{'\\partial u^i / \\partial x^j'}</Math>, and each covariant index by the inverse Jacobian, so a <Math>{'(1, 1)'}</Math>-tensor keeps its trace and determinant. The components are written in terms of the old coordinates, their values at each point. To write them in terms of the new coordinates, give their symbols as <code>to</code> and the old coordinates as expressions in them as <code>inverse</code>. Apply it to the metric to find the metric in a new chart.</>}
                args={[
                    ['A', 'Tensor', <>The tensor to transform, of any type, whose components are in the old coordinates.</>],
                    ['old', 'Tuple{Num}', <>The old coordinate symbols.</>],
                    ['new', 'Tuple', <>The new coordinates as expressions in the old ones.</>],
                ]}
                kwargs={[
                    ['to', 'Tuple{Num}', 'nothing', <>The new coordinate symbols, to write the result in terms of. Needs <code>inverse</code>.</>],
                    ['inverse', 'Tuple', 'nothing', <>The old coordinates as expressions in the new coordinate symbols <code>to</code>.</>],
                    ['simple', 'Bool', 'false', <>When <code>true</code>, applies <code>simplify</code> to the result.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# A radial vector field is (r, 0) in polar coordinates
@variables x y
polar = (sqrt(x^2 + y^2), atan(y, x))

X = Tensor([x, y])
transform(X, (x, y), polar, simple=true)`}
                    result={`(1, 0)-Tensor
Num[sqrt(x^2 + y^2), 0]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The Euclidean metric in polar coordinates, at each point (x, y)
g = Tensor([1 0; 0 1], :co, :co)
transform(g, (x, y), polar, simple=true)`}
                    result={`(0, 2)-Tensor
Num[1 0; 0 x^2 + y^2]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# Written in the new coordinates u = x + y, v = x - y
@variables u v
shear = (x + y, x - y)
back = ((u + v) / 2, (u - v) / 2)

transform(g, (x, y), shear, to=(u, v), inverse=back, simple=true)`}
                    result={`(0, 2)-Tensor
Num[1//2 0; 0 1//2]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# Covectors use the inverse Jacobian: dx = (du + dv) / 2
dx = Tensor([1, 0]')
transform(dx, (x, y), shear, to=(u, v), inverse=back, simple=true)`}
                    result={`(0, 1)-Tensor
Num[1//2, 1//2]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The trace and determinant of a (1, 1)-tensor are the same in every chart
L = Tensor([2 -1; 5 3])
Lp = transform(L, (x, y), shear, simple=true)
tr(Lp), det(Lp)`}
                    result={`(5, 11)`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The new coordinates must match the old ones in number
transform(X, (x, y), (x, y, x))`}
                    result={`ERROR: A coordinate change needs as many new coordinates as old ones, but there are 2 old and 3 new`}
                />
            </FunctionDocs>

            <FunctionDocs
                id="transform-basis"
                name="transform"
                code={`transform(e::Basis, old, new; to=nothing, inverse=nothing, simple=false)`}
                description={<>Transforms a vector or covector <Ref to={refLinks.Basis}>Basis</Ref> to a new chart. Basis vectors change the opposite way to components, so the new basis vector is <Math>{'e\'_i = (\\partial x^j / \\partial u^i) e_j'}</Math>, and a covector basis changes with the Jacobian itself. The arguments are the same as for a tensor.</>}
                args={[
                    ['e', 'Basis', <>A vector or covector basis with one element per coordinate.</>],
                    ['old', 'Tuple{Num}', <>The old coordinate symbols.</>],
                    ['new', 'Tuple', <>The new coordinates as expressions in the old ones.</>],
                ]}
                kwargs={[
                    ['to', 'Tuple{Num}', 'nothing', <>The new coordinate symbols, to write the result in terms of. Needs <code>inverse</code>.</>],
                    ['inverse', 'Tuple', 'nothing', <>The old coordinates as expressions in the new coordinate symbols <code>to</code>.</>],
                    ['simple', 'Bool', 'false', <>When <code>true</code>, applies <code>simplify</code> to the result.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`# The Cartesian basis in the sheared coordinates
@variables x y
shear = (x + y, x - y)
e = Basis([Tensor([1, 0]), Tensor([0, 1])])
transform(e, (x, y), shear, simple=true)`}
                    result={`(1, 0)-Basis
Num[1//2, 1//2]
Num[1//2, -1//2]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The polar basis vectors at points of the plane: e_r keeps its length and e_θ grows with r
@variables x y r θ
polar = (sqrt(x^2 + y^2), atan(y, x))
e = transform(Basis([Tensor([1, 0]), Tensor([0, 1])]), (x, y), polar;
    to=(r, θ), inverse=(r*cos(θ), r*sin(θ)))

e_r, e_θ = lambdify(e.elements[1], (r, θ)), lambdify(e.elements[2], (r, θ))
e_r((2.0, π/4)), e_θ((2.0, π/4))`}
                    result={`([0.7071067811865476, 0.7071067811865475], [-1.414213562373095, 1.4142135623730951])`}
                    img={coordinate_change}
                />
            </FunctionDocs>

            <h2 className="learn-title">On a Surface</h2>
            <p className="learn-body">
                Coordinate changes work the same way on an embedded surface, where the metric is not flat.
                The surface does not move, and only the numbers describing it do. A new chart gives a
                different metric, but the same lengths, areas and curvature.
            </p>
            <CodeBlock lang="julia" inset={60}
                code={`# The sphere's metric in stereographic coordinates (X, Y), which are tan(θ/2) times (cos φ, sin φ)
sphere(a, b) = [cos(b)*sin(a), sin(b)*sin(a), cos(a)]
S = Manifold((θ, φ), sphere; ranges=(range(0, π, 40), range(0, 2π, 40)))

@variables X Y
stereo = (tan(θ/2)*cos(φ), tan(θ/2)*sin(φ))
back = (2atan(sqrt(X^2 + Y^2)), atan(Y, X))
g = transform(S.metric, (θ, φ), stereo; to=(X, Y), inverse=back)

# At the point (1, 0.5) it is a multiple of the identity, 4 / (1 + X² + Y²)²
round.(lambdify(g, (X, Y))((1.0, 0.5)), digits=4)`}
                result={`2×2 Matrix{Float64}:
 0.7901  0.0
 0.0     0.7901`}
            />
            <CodeBlock lang="julia" inset={60}
                code={`4 / (1 + 1.0^2 + 0.5^2)^2`}
                result={`0.7901234567901234`}
            />
            <CodeBlock lang="julia" inset={60}
                code={`# Where the chart sits on the sphere, with its basis vectors e_X (blue) and e_Y (orange)
stereographic(p, q) = [2p, 2q, 1 - p^2 - q^2] / (p^2 + q^2 + 1)
E = Manifold((X, Y), stereographic; ranges=(range(-4, 4, 120), range(-4, 4, 120)))

plot_surface!(ax3, E)
for c in -1.5:0.5:1.5
    plot_path!(ax3, E, t -> [c, t], range(-8, 8, 400), linewidth=2)
    plot_path!(ax3, E, t -> [t, c], range(-8, 8, 400), linewidth=2)
end
points = [[p, q] for p in -1:0.5:1 for q in -1:0.5:1]
plot_vectors!(ax3, E, points, [Tensor([1.0, 0.0]) for _ in points], lengthscale=0.25)
plot_vectors!(ax3, E, points, [Tensor([0.0, 1.0]) for _ in points], lengthscale=0.25)`}
                img={stereographic}
            />
            <CodeBlock lang="julia" inset={60}
                code={`# A shear of the torus's angles, (s, t) = (θ + φ, φ), preserves its area: the determinant of the metric is the same
torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 40), range(0, 2π, 40)))

@variables s t
h = transform(T.metric, (θ, φ), (θ + φ, φ); to=(s, t), inverse=(s - t, t))

det(lambdify(T.metric, (θ, φ))((0.7, 1.1))), det(lambdify(h, (s, t))((1.8, 1.1)))`}
                result={`(7.644352320588076, 7.644352320588075)`}
            />

            <PageNav prev="Curvature" next="Simplify & Evaluate" />
        </>
    );
}
