import { useEffect } from 'react';
import style from './gallery.module.css';
import Topbar from '../components/Topbar/Topbar';
import klein_geodesic from '../assets/learn/klein_geodesic.png';
import surfaces_gallery from '../assets/learn/surfaces_gallery.png';
import geodesic_fan from '../assets/learn/geodesic_fan.png';
import torus_geodesics from '../assets/learn/torus_geodesics.png';
import holonomy from '../assets/learn/holonomy.png';
import stereographic from '../assets/learn/stereographic.png';
import coordinate_change from '../assets/learn/coordinate_change.png';
import torus_curvature from '../assets/learn/torus_curvature.png';
import scalar_sphere from '../assets/learn/scalar_sphere.png';
import vectors_gradient from '../assets/learn/vectors_gradient.png';
import indicatrix from '../assets/learn/indicatrix.png';
import poincare from '../assets/learn/poincare.png';
import wavefronts from '../assets/learn/wavefronts.png';
import curvature_lines from '../assets/learn/curvature_lines.png';
import embedding_diagram from '../assets/learn/embedding_diagram.png';
import lightcones from '../assets/learn/lightcones.png';
import wavefront_anim from '../assets/learn/wavefront_anim.mp4';
import spherical_pendulum from '../assets/learn/spherical_pendulum.png';
import pendulum_phase from '../assets/learn/pendulum_phase.png';
import schwarzschild_orbits from '../assets/learn/schwarzschild_orbits.png';
import wormhole from '../assets/learn/wormhole.png';
import gravitational_waves from '../assets/learn/gravitational_waves.png';
import gw_anim from '../assets/learn/gw_anim.mp4';
import contours_sphere from '../assets/learn/contours_sphere.png';
import covectors_polar from '../assets/learn/covectors_polar.png';
import covectors_sphere from '../assets/learn/covectors_sphere.png';
import covectors_basis from '../assets/learn/covectors_basis.png';
import geodesic_tangents from '../assets/learn/geodesic_tangents.png';

// wide marks the pictures that span two columns
const PLOTS = [
    {
        title: 'A few more surfaces',
        body: 'A Klein bottle, a Möbius strip and a catenoid, each plotted from nothing but an embedding.',
        img: surfaces_gallery, wide: true,
    },
    {
        title: 'Geodesics on a Klein bottle',
        body: 'The bottle crosses itself in 3D, but not in its own coordinates, so its geodesics pass straight through.',
        img: klein_geodesic,
    },
    {
        title: 'Geodesics winding a torus',
        body: 'Four geodesics solved from the embedding alone, some closing up and some filling the surface.',
        img: torus_geodesics,
    },
    {
        title: 'Curvature changes how geodesics spread',
        body: 'The same fan of geodesics on a sphere, where they converge, and on a saddle, where they spread apart.',
        img: geodesic_fan, wide: true,
    },
    {
        title: 'Holonomy',
        body: 'A vector parallel transported around a loop does not come back to itself. The angle it turns through is the loop’s enclosed curvature.',
        img: holonomy,
    },
    {
        title: 'Charts on a sphere',
        body: 'The stereographic chart, with its coordinate lines and basis vectors. The basis shrinks away from the origin, which is the conformal factor of the metric.',
        img: stereographic,
    },
    {
        title: 'The polar basis',
        body: 'eₓ keeps its length while eᵰ grows with the radius, from a coordinate change of the Cartesian basis.',
        img: coordinate_change,
    },
    {
        title: 'Gaussian curvature of a torus',
        body: 'Positive on the outside, negative around the hole, found symbolically from the embedding.',
        img: torus_curvature,
    },
    {
        title: 'A scalar field on a sphere',
        body: 'Any symbolic expression in the coordinates can be mapped over the surface.',
        img: scalar_sphere,
    },
    {
        title: 'A gradient field',
        body: 'The gradient of a scalar field on the sphere, built from a partial derivative and the metric, drawn as arrows.',
        img: vectors_gradient,
    },
    {
        title: 'Tangents along a geodesic',
        body: 'The velocity of a geodesic, drawn along its path. A geodesic is a path that keeps pointing the way it was going.',
        img: geodesic_tangents,
    },
    {
        title: 'Distortion of a map',
        body: 'Tissot\u2019s indicatrix: a circle of the same size on the globe, drawn on two maps. Longitude and latitude stretch it toward the poles. Mercator keeps it round but makes it grow.',
        img: indicatrix, wide: true,
    },
    {
        title: 'Waves on a surface that wraps back on itself',
        body: 'Wavefronts from a point on a torus and on a Klein bottle. Where they meet themselves again they fold and cross.',
        img: wavefronts, wide: true,
    },
    {
        title: 'Lines of curvature',
        body: 'The directions a surface bends most and least, which always cross at right angles. On a monkey saddle they fan out in three directions from the umbilic at its center.',
        img: curvature_lines, wide: true,
    },
    {
        title: 'The hyperbolic plane',
        body: 'No embedding in 3D is needed. Circles of one hyperbolic size shrink toward the edge of the disk, geodesics are arcs, and wavefronts are circles.',
        img: poincare, wide: true,
    },
    {
        title: 'A black hole as a funnel',
        body: 'The space around a black hole, built into a surface from its metric alone. A particle is deflected as it falls past.',
        img: embedding_diagram,
    },
    {
        title: 'Light cones',
        body: 'Null directions of the Schwarzschild spacetime. In static coordinates they narrow toward the horizon, and in Eddington-Finkelstein coordinates they tip over and inside it everything falls inward.',
        img: lightcones, wide: true,
    },
    {
        title: 'A spherical pendulum',
        body: 'The motion of a pendulum is a geodesic of the Jacobi metric, which stretches a sphere by the height of the bob. It traces a rosette around the bottom.',
        img: spherical_pendulum,
    },
    {
        title: 'Pendulum phase portrait',
        body: 'Each curve is a null geodesic of a Lorentzian metric with the pendulum\u2019s potential built in. Swings are closed loops, full turns are waves, and the orange curve is the separatrix.',
        img: pendulum_phase, wide: true,
    },
    {
        title: 'Orbits and light around a black hole',
        body: 'A precessing orbit in the Schwarzschild metric, and light bent past the hole. Rays aimed within 3\u221a3 m are captured, and the dashed circle is the photon sphere.',
        img: schwarzschild_orbits, wide: true,
    },
    {
        title: 'A wormhole',
        body: 'The space of a wormhole as a surface of revolution. Geodesics from one point pass through the throat or turn back, depending on their angular momentum.',
        img: wormhole,
    },
    {
        title: 'A gravitational wave',
        body: 'A ring of particles at rest in a passing wave, in their own proper distances. Plus polarization stretches along the axes, and cross along the diagonals.',
        img: gravitational_waves, wide: true,
    },
    {
        title: 'The wave in motion',
        body: 'The same ring over two cycles of both polarizations.',
        video: gw_anim,
    },
    {
        title: 'Contours on a sphere',
        body: 'The curves where a scalar field is constant, found in the chart and drawn through the embedding, so they lie on the surface. They are the level lines of the covector df, all at once.',
        img: contours_sphere,
    },
    {
        title: 'Covectors in polar coordinates',
        body: 'The covector dr is drawn as the circles it is constant on, and d\u03b8 as the rays. The lines follow the field, so they curve, and they need no metric.',
        img: covectors_polar,
    },
    {
        title: 'A covector field',
        body: 'The differential of a function on the sphere, drawn as level lines with no metric. The lines are close where the function changes quickly and sparse near its extremes.',
        img: covectors_sphere,
    },
    {
        title: 'Coordinate covectors',
        body: 'The covectors d\u03b8 (orange) and d\u03c6 (blue) at each point form a grid of cells. A vector\u2019s value on each is the number of lines it crosses.',
        img: covectors_basis,
    },
    {
        title: 'A wavefront spreading',
        body: 'Distance from a point on a torus, as a wave expanding until it overlaps itself.',
        video: wavefront_anim,
    },
];

export default function Gallery() {
    useEffect(() => {
        document.title = 'Gallery — Covariant.jl';
    }, []);

    return (
        <>
            <Topbar />
            <div className={`${style.page} page-fade-in`}>
                <div className={style.wrap}>
                    <h1 className={style.title}>Gallery</h1>
                    <p className={style.lead}>
                        Every picture here is made by the plotting functions in a few lines of Julia, from a metric
                        or an embedding. Hover over a picture to see what it shows.
                    </p>
                    <div className={style.grid}>
                        {PLOTS.map((p) => (
                            <figure key={p.title} className={`${style.card} ${p.wide ? style.wide : ''}`}>
                                {p.video ? (
                                    <video
                                        className={style.img}
                                        src={p.video}
                                        aria-label={p.title}
                                        autoPlay
                                        loop
                                        muted
                                        playsInline
                                    />
                                ) : (
                                    <img
                                        className={style.img}
                                        src={p.img}
                                        alt={p.title}
                                        loading="lazy"
                                        decoding="async"
                                    />
                                )}
                                <figcaption className={style.caption}>
                                    <p className={style.cardTitle}>{p.title}</p>
                                    <p className={style.cardBody}>{p.body}</p>
                                </figcaption>
                            </figure>
                        ))}
                    </div>
                </div>
            </div>
        </>
    );
}
