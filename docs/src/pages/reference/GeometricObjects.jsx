import TypeDocs from '../../components/Docs/TypeDocs';
import PageNav from '../../components/PageNav/PageNav';
import CodeBlock from '../../components/Code/CodeBlock';
import Math from '../../components/Math/Math';
import Ref from '../../components/Ref/Ref';
import { refLinks } from '../../data/nav';

export default function GeometricObjects() {
    return (
        <>
            <h1 className="learn-title">Geometric Objects</h1>

            <TypeDocs
                id="tensor"
                name="Tensor"
                code={`struct Tensor{T, R}`}
                description={<>A geometric object that transforms predictably under coordinate changes. A tensor's type <Math>{'(m, n)'}</Math> describes how its components transform — following <Math>{'m'}</Math> contravariant and <Math>{'n'}</Math> covariant transformations — with rank <Math>{'R = m + n'}</Math> total indices. A <code>Tensor</code> is built from an array and the variance of each index, with shortcuts for a vector, an adjoint (covector), and a matrix.</>}
                fields={[
                    ['data', 'Array{T, R}', <>The component array of the tensor, with one dimension per index.</>],
                    ['variance', 'NTuple{R, Symbol}', <>A tuple of length <Math>{'R'}</Math> where each entry is either <code>:contra</code> or <code>:co</code>, recording the variance of each index.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`v = Tensor([1, 2])         # (1, 0)-tensor — vector
ω = Tensor([-3, 1]')       # (0, 1)-tensor — covector`}
                    result={`(1, 0)-Tensor
[1, 2]
(0, 1)-Tensor
[-3, 1]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`L = Tensor([4 -2; 1 1])   # (1, 1)-tensor — linear map
g = Tensor([2 1; 1 2], :co, :co)  # (0, 2)-tensor — bilinear form`}
                    result={`(1, 1)-Tensor
[4 -2; 1 1]
(0, 2)-Tensor
[2 1; 1 2]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# The pattern extends naturally to higher rank
T = Tensor([1 0; -1 3;;; 0 1; 2 0], :contra, :contra, :co)`}
                    result={`(2, 1)-Tensor
[1 0; -1 3;;; 0 1; 2 0]`}
                />
            </TypeDocs>

            <TypeDocs
                id="basis"
                name="Basis"
                code={`struct Basis`}
                description={<>An ordered collection of <Ref to={refLinks.Tensor}>Tensor</Ref>s sharing the same variance, forming a frame for a vector space. A basis is required for computing the metric tensor and connection coefficients, and can be contracted with an <code>IndexedTensor</code> to express components as a linear combination of basis elements. All elements must share identical variance, which the constructor enforces.</>}
                fields={[
                    ['elements', 'Array', <>The ordered array of basis tensors.</>],
                    ['variance', 'Tuple', <>The shared variance of every element, e.g. <code>(:contra,)</code> for a vector basis or <code>(:co,)</code> for a covector basis.</>],
                ]}
            >
                <h3 className="learn-heading">Examples</h3>
                <CodeBlock lang="julia" inset={60}
                    code={`e = Basis([
    Tensor([1, 0]),
    Tensor([0, 1])
])
e[2]   # Integer indexing returns the element`}
                    result={`(1, 0)-Tensor
[0, 1]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# Symbolic indexing and contraction yields a linear combination
v = Tensor([3, -2])
v[:i] * e[:i]`}
                    result={`(1, 0)-Tensor
[3, -2]`}
                />
                <CodeBlock lang="julia" inset={60}
                    code={`# Two bases can be combined with the tensor product
ε = Basis([Tensor([1, 0]'), Tensor([0, 1]')])
e ⊗ ε`}
                    result={`(1, 1)-Basis
[1 0; 0 0]
[0 1; 0 0]
[0 0; 1 0]
[0 0; 0 1]`}
                />
            </TypeDocs>

            <PageNav next="Special Objects" />
        </>
    );
}