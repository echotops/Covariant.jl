import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import ScrollToTop from './components/ScrollToTop/ScrollToTop';
import Search from './components/Search/Search';
import Home from './pages/Home';
import Gallery from './pages/Gallery';
import Layout from './components/Layout/Layout';
import {
    GettingStarted,
    Tensors,
    TensorAlgebra,
    DifferentialGeometry,
    DifferentialForms,
    Symbolic,
    Visualization,
    Solver,
    Physics,
} from './pages/learn';
import {
    GeometricObjects,
    SpecialObjects,
    DifferentialOperators,
    Constructors,
    Indexing,
    TensorOperations,
    IndexedArithmetic,
    SymmetryDuality,
    Derivatives,
    HodgeStar,
    MetricConnections,
    Curvature,
    CoordinateChanges,
    SimplifyEvaluate,
    SurfacesPaths,
    ScalarFields,
    VectorFields,
    CovectorFields,
    AdvancedPlots,
    Geodesics,
    ParallelTransport,
} from './pages/reference';

export default function App() {
    return (
        <BrowserRouter basename="/Covariant.jl">
            <ScrollToTop />
            <Search />
            <Routes>
                <Route path="/" element={<Navigate to="/home" replace />} />
                <Route path="/home" element={<Home />} />
                <Route path="/gallery" element={<Gallery />} />
                <Route element={<Layout />}>
                    <Route path="/learn/getting-started" element={<GettingStarted />} />
                    <Route path="/learn/tensors" element={<Tensors />} />
                    <Route path="/learn/tensor-algebra" element={<TensorAlgebra />} />
                    <Route path="/learn/differential-geometry" element={<DifferentialGeometry />} />
                    <Route path="/learn/differential-forms" element={<DifferentialForms />} />
                    <Route path="/learn/symbolic" element={<Symbolic />} />
                    <Route path="/learn/visualization" element={<Visualization />} />
                    <Route path="/learn/solver" element={<Solver />} />
                    <Route path="/learn/physics" element={<Physics />} />
                    <Route path="/reference/geometric-objects" element={<GeometricObjects />} />
                    <Route path="/reference/special-objects" element={<SpecialObjects />} />
                    <Route path="/reference/differential-operators" element={<DifferentialOperators />} />
                    <Route path="/reference/constructors" element={<Constructors />} />
                    <Route path="/reference/indexing" element={<Indexing />} />
                    <Route path="/reference/tensor-operations" element={<TensorOperations />} />
                    <Route path="/reference/indexed-arithmetic" element={<IndexedArithmetic />} />
                    <Route path="/reference/symmetry-and-duality" element={<SymmetryDuality />} />
                    <Route path="/reference/derivatives" element={<Derivatives />} />
                    <Route path="/reference/hodge-star" element={<HodgeStar />} />
                    <Route path="/reference/metric-and-connections" element={<MetricConnections />} />
                    <Route path="/reference/curvature" element={<Curvature />} />
                    <Route path="/reference/coordinate-changes" element={<CoordinateChanges />} />
                    <Route path="/reference/simplify-evaluate" element={<SimplifyEvaluate />} />
                    <Route path="/reference/surfaces-and-paths" element={<SurfacesPaths />} />
                    <Route path="/reference/scalar-fields" element={<ScalarFields />} />
                    <Route path="/reference/vector-fields" element={<VectorFields />} />
                    <Route path="/reference/covector-fields" element={<CovectorFields />} />
                    <Route path="/reference/advanced-plots" element={<AdvancedPlots />} />
                    <Route path="/reference/geodesics" element={<Geodesics />} />
                    <Route path="/reference/parallel-transport" element={<ParallelTransport />} />
                </Route>
            </Routes>
        </BrowserRouter>
    );
}