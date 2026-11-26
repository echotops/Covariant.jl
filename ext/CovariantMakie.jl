module CovariantMakie

using Covariant
using GLMakie
using LinearAlgebra

const DEFAULT_COLOR = RGBf(0.486, 0.596, 1.0)

# Internal. Curves drawn on a surface are pulled slightly toward the camera so the faceted mesh does not cut through them
const CURVE_DEPTH = (depth_shift=-2f-3,)
curve_defaults(M::Manifold) = M.embedding === nothing ? (;) : CURVE_DEPTH

is_embedded(M::Manifold) = M.embedding !== nothing

function require_embedded(M::Manifold, name)
    is_embedded(M) || error("$name needs a Manifold with an embedding")
end

# Internal. The ranges to plot over, for a 2-dimensional manifold
function plot_ranges(M::Manifold)
    length(M.coordinates) == 2 || error("Plotting needs a 2-dimensional manifold")
    M.ranges === nothing && error("Plotting needs a Manifold with ranges")
    return M.ranges
end

# Internal. The coordinate points to sample a field at, subsampled by spacing
function grid_points(M::Manifold, spacing=1)
    us, vs = plot_ranges(M)
    return vec([(u, v) for u in us[begin:spacing:end], v in vs[begin:spacing:end]])
end

# Internal. Where a coordinate point is drawn
function base_point(M::Manifold, p)
    is_embedded(M) || return Point2f(p...)
    x = M.embedding(p...)
    return length(x) == 2 ? Point2f(x...) : Point3f(x...)
end

# Internal. A vector in the plane or in space, whichever the embedding is into
display_vector(v) = length(v) == 2 ? Vec2f(v...) : Vec3f(v...)

# Internal. Turns vector components at a coordinate point into a vector to draw. Components are
# lifted through the basis on an embedded surface, or the coordinate basis of the embedding if it has no
# basis, and drawn as given on a flat one.
function tangent_vector(M::Manifold)
    if !is_embedded(M)
        return (p, c) -> Vec2f(c...)
    end
    if M.basis === nothing
        return (p, c) -> display_vector(sum(c[i] * e for (i, e) in enumerate(embedding_basis(M.embedding, p))))
    end
    basis_fns = [lambdify(e, M.coordinates) for e in M.basis.elements]
    return (p, c) -> display_vector(sum(c[i] * basis_fns[i](p) for i in eachindex(c)))
end

# Internal. Draws arrows colored by length, with the colorrange centered on zero
function draw_arrows!(ax, M::Manifold, points, vecs, normalize, kwargs)
    defaults = (lengthscale=1, colormap=:viridis,)
    lengths = [hypot(v...) for v in vecs]
    if normalize
        vecs = vecs ./ lengths
    end
    clim = maximum(abs.(lengths))
    arrows = ax isa Axis3 ? arrows3d! : arrows2d!
    return arrows(ax, points, vecs, color=lengths, colorrange=(-clim, clim);
        merge(defaults, kwargs)...
    )
end

"""
Plot an embedded surface in an Axis3
"""
function Covariant.plot_surface!(ax, M::Manifold; kwargs...)
    require_embedded(M, "plot_surface!")
    defaults = (colormap=[:grey, :grey],)
    us, vs = plot_ranges(M)
    points = [M.embedding(u, v) for u in us, v in vs]
    return surface!(ax, getindex.(points, 1), getindex.(points, 2), getindex.(points, 3);
        merge(defaults, kwargs)...
    )
end

"""
Plot a scalar field on a surface
"""
function Covariant.plot_scalar!(ax, M::Manifold, f; kwargs...)
    F = lambdify(f, M.coordinates)
    us, vs = plot_ranges(M)
    scalars = [F((u, v)) for u in us, v in vs]
    if is_embedded(M)
        defaults = (colormap=:viridis,)
        points = [M.embedding(u, v) for u in us, v in vs]
        return surface!(ax, getindex.(points, 1), getindex.(points, 2), getindex.(points, 3), color=scalars;
            merge(defaults, kwargs)...
        )
    end
    defaults = (colormap=:viridis, interpolate=false,)
    return heatmap!(ax, us, vs, scalars; merge(defaults, kwargs)...)
end

"""
Plot a vector field, a (1, 0)-tensor of symbolic components, over a surface
"""
function Covariant.plot_vectors!(ax, M::Manifold, X::Tensor; spacing=1, normalize=false, kwargs...)
    components = lambdify(X, M.coordinates)
    tangent = tangent_vector(M)
    points = grid_points(M, spacing)
    vecs = [tangent(p, components(p)) for p in points]
    return draw_arrows!(ax, M, [base_point(M, p) for p in points], vecs, normalize, kwargs)
end

"""
Plot individual vectors at given coordinate positions on a surface
"""
function Covariant.plot_vectors!(ax, M::Manifold, positions, Xs; normalize=false, kwargs...)
    tangent = tangent_vector(M)
    vecs = [tangent(p, X.data) for (p, X) in zip(positions, Xs)]
    return draw_arrows!(ax, M, [base_point(M, p) for p in positions], vecs, normalize, kwargs)
end

"""
Plot a parametric path on a surface
"""
function Covariant.plot_path!(ax, M::Manifold, path, times; kwargs...)
    defaults = (linewidth=2, color=:lightblue, curve_defaults(M)...)
    points = [base_point(M, path(t)) for t in times]
    return lines!(ax, points; merge(defaults, kwargs)...)
end

# Internal. The contour lines, in chart coordinates, where the values on the grid cross the height h, found by marching
# squares. Each cell with a crossing gets a segment between points interpolated on its edges, and the segments are joined
# through the edges they share into lines, which are closed where they come back to where they began.
function contour_lines(us, vs, values, h)
    segments = Tuple{NTuple{3, Int}, NTuple{3, Int}}[]
    points = Dict{NTuple{3, Int}, Tuple{Float64, Float64}}()
    # An edge is named by whether it runs along the first or the second coordinate, and the node it starts from
    cross(p, q) = (p > h) != (q > h)
    function crossing!(key, p, q, P, Q)
        t = (h - p) / (q - p)
        points[key] = (P[1] + t * (Q[1] - P[1]), P[2] + t * (Q[2] - P[2]))
        return key
    end
    for i in 1:length(us)-1, j in 1:length(vs)-1
        a, b, c, d = values[i, j], values[i+1, j], values[i+1, j+1], values[i, j+1]
        all(isfinite, (a, b, c, d)) || continue
        A, B, C, D = (us[i], vs[j]), (us[i+1], vs[j]), (us[i+1], vs[j+1]), (us[i], vs[j+1])
        bottom = cross(a, b) ? crossing!((1, i, j), a, b, A, B) : nothing
        right = cross(b, c) ? crossing!((2, i + 1, j), b, c, B, C) : nothing
        top = cross(d, c) ? crossing!((1, i, j + 1), d, c, D, C) : nothing
        left = cross(a, d) ? crossing!((2, i, j), a, d, A, D) : nothing
        found = [e for e in (bottom, right, top, left) if e !== nothing]
        if length(found) == 2
            push!(segments, (found[1], found[2]))
        elseif length(found) == 4
            # A saddle: the center decides which pairs of edges are joined
            if (a > h) == ((a + b + c + d) / 4 > h)
                push!(segments, (bottom, right), (top, left))
            else
                push!(segments, (bottom, left), (right, top))
            end
        end
    end
    touching = Dict{NTuple{3, Int}, Vector{Int}}()
    for (n, (a, b)) in enumerate(segments)
        push!(get!(touching, a, Int[]), n)
        push!(get!(touching, b, Int[]), n)
    end
    used = falses(length(segments))
    function follow(n, key)
        chain = [key]
        while true
            used[n] = true
            a, b = segments[n]
            key = a == key ? b : a
            push!(chain, key)
            later = findfirst(m -> !used[m], touching[key])
            later === nothing && break
            n = touching[key][later]
        end
        return chain
    end
    chains = Vector{NTuple{3, Int}}[]
    # Lines that end at the edge of the ranges first, and then the closed ones
    for (key, at) in touching
        length(at) == 1 && !used[at[1]] && push!(chains, follow(at[1], key))
    end
    for n in eachindex(segments)
        used[n] || push!(chains, follow(n, segments[n][1]))
    end
    return [[points[key] for key in chain] for chain in chains]
end

function Covariant.plot_contours!(ax, M::Manifold, f; levels=10, colormap=:viridis, kwargs...)
    us, vs = plot_ranges(M)
    F = lambdify(f, M.coordinates)
    values = [Float64(F((u, v))) for u in us, v in vs]
    finite = filter(isfinite, vec(values))
    isempty(finite) && error("The field has no finite values on the ranges of the manifold")
    lo, hi = extrema(finite)
    heights = levels isa Integer ? collect(range(lo, hi, levels + 2))[2:end-1] : collect(Float64, levels)
    points = typeof(base_point(M, (us[1], vs[1])))[]
    colors = Float64[]
    for h in heights, line in contour_lines(us, vs, values, h)
        for p in line
            push!(points, base_point(M, p))
            push!(colors, h)
        end
        push!(points, typeof(points[end])(NaN))
        push!(colors, NaN)
    end
    isempty(points) && error("No contours: the levels are outside the values of the field, which are from $lo to $hi")
    defaults = (linewidth=2, curve_defaults(M)...)
    return lines!(ax, points; color=colors, colormap, colorrange=(lo, hi), merge(defaults, kwargs)...)
end

# Internal. A covector is drawn as a few of the level lines of its linear function, with the one through the point in
# the middle. The lines run along the direction it sends to zero, (-a2, a1), and a vector that it takes to 1 reaches the
# next line, here the coordinate vector along the axis it acts on most. That needs no metric. The lines are not
# straight: each is traced through the chart, following the direction the covector field sends to zero at each point,
# and then drawn through the embedding, so on a surface they curve with it and stay on it.
#
# The size of each drawing is a fraction of the distance, as drawn, to the nearest other point, so the pictures
# are as large as the room they have, and smaller, for instance, near the poles of a sphere where the points crowd.
# Within it, the lines of the covector of median value per drawn length are a quarter of the cell apart, and the
# others in proportion, between a tenth of the cell and half of it, so that the lines stay in their cell.
# Lines are colored from low to high, which shows the way the covector increases.
function draw_covectors!(ax, M::Manifold, positions, fields, size, lines, kwargs)
    length(M.coordinates) == 2 || error("plot_covectors! needs a 2-dimensional manifold")
    tangent = tangent_vector(M)
    # The components in the chart of a vector that is drawn
    chart(x, v) = is_embedded(M) ? hcat(embedding_basis(M.embedding, x)...) \ v : v
    shown = [base_point(M, p) for p in positions]
    nearest(k) = minimum((hypot((shown[j] .- shown[k])...) for j in eachindex(shown) if j != k); init=Inf)
    keep = [k for k in eachindex(positions) if !all(iszero, fields[k](positions[k]))]
    isempty(keep) && error("All the covectors are zero, so there is nothing to draw")
    # The axis each covector acts on most, and its value per unit of drawn length along it
    axis = Dict(k => argmax(abs.(fields[k](positions[k]))) for k in keep)
    along(k) = (e = zeros(2); e[axis[k]] = 1; tangent(positions[k], e))
    value = Dict(k => abs(fields[k](positions[k])[axis[k]]) / hypot(along(k)...) for k in keep)
    # The covector of median value is the reference for how far apart the lines are
    ordered = sort(collect(values(value)))
    reference = ordered[(length(ordered) + 1) ÷ 2]
    points = typeof(shown[first(keep)])[]
    colors = Float64[]
    nodes = 10
    for k in keep
        field = fields[k]
        a = field(positions[k])
        d = nearest(k)
        cell = size * (isfinite(d) ? d : 1.0)
        spacing = clamp(cell / 4 * reference / value[k], cell / 10, cell / 2)
        # The drawn step from one line to the next, in the direction the covector takes to higher values
        across = along(k) .* (sign(a[axis[k]]) * spacing / hypot(along(k)...))
        offset = chart(positions[k], across)
        direction(x, orientation) = begin
            b = field(x)
            all(isfinite, b) && !all(iszero, b) || return zeros(2)
            v = tangent(x, [-b[2], b[1]])
            return orientation .* chart(x, v) ./ hypot(v...)
        end
        for m in range(-(lines - 1) / 2, (lines - 1) / 2, lines)
            x0 = collect(Float64, positions[k]) .+ m .* offset
            curve = Vector{Float64}[]
            for orientation in (-1, 1)
                x, h, xs = x0, cell / 2 / nodes, [x0]
                for _ in 1:nodes
                    k1 = direction(x, orientation)
                    k2 = direction(x .+ h / 2 .* k1, orientation)
                    k3 = direction(x .+ h / 2 .* k2, orientation)
                    k4 = direction(x .+ h .* k3, orientation)
                    x = x .+ h .* (k1 .+ 2 .* k2 .+ 2 .* k3 .+ k4) ./ 6
                    push!(xs, x)
                end
                append!(curve, orientation < 0 ? reverse(xs[2:end]) : xs)
            end
            for x in curve
                push!(points, base_point(M, x))
                push!(colors, m)
            end
            push!(points, typeof(points[end])(NaN))
            push!(colors, NaN)
        end
    end
    defaults = (colormap=:viridis, linewidth=2, curve_defaults(M)...)
    half = max((lines - 1) / 2, 1)
    return lines!(ax, points; color=colors, colorrange=(-half, half), merge(defaults, kwargs)...)
end

function require_covector(X::Tensor)
    X.variance == (:co,) || error("plot_covectors! needs a covector, a (0, 1)-tensor")
end

function Covariant.plot_covectors!(ax, M::Manifold, α::Tensor; spacing=1, size=0.8, lines=3, kwargs...)
    require_covector(α)
    components = lambdify(α, M.coordinates)
    field = x -> Float64.(collect(components(x)))
    points = grid_points(M, spacing)
    return draw_covectors!(ax, M, points, fill(field, length(points)), size, lines, kwargs)
end

function Covariant.plot_covectors!(ax, M::Manifold, positions, αs; size=0.8, lines=3, kwargs...)
    foreach(require_covector, αs)
    return draw_covectors!(ax, M, positions, [x -> Float64.(collect(α.data)) for α in αs], size, lines, kwargs)
end

"""
Plot the path of a solved Trajectory on a manifold
"""
function Covariant.plot_path!(ax, M::Manifold, T::Trajectory; kwargs...)
    defaults = (linewidth=2, color=:lightblue, curve_defaults(M)...)
    return lines!(ax, [base_point(M, p) for p in T.positions]; merge(defaults, kwargs)...)
end

"""
Plot vectors along a solved Trajectory: the transported vectors if it has them, or its velocities

Choose with `which=:vectors` or `which=:velocities`.
"""
function Covariant.plot_vectors!(ax, M::Manifold, T::Trajectory; which=nothing, spacing=1, normalize=false, kwargs...)
    which = which === nothing ? (T.vectors !== nothing ? :vectors : :velocities) : which
    components = getfield(T, which)
    components === nothing && error("The trajectory has no $which")
    tangent = tangent_vector(M)
    indices = 1:spacing:length(T.positions)
    points = [base_point(M, T.positions[i]) for i in indices]
    vecs = [tangent(T.positions[i], components[i]) for i in indices]
    return draw_arrows!(ax, M, points, vecs, normalize, kwargs)
end

# Internal. The unit tangent vectors of a metric g, in the chart: the circle of length radius, as chart vectors
function unit_circle_vectors(g, radius, n=60)
    L = cholesky(Symmetric(g)).L
    return [radius * (L' \ [cos(t), sin(t)]) for t in range(0, 2π, n + 1)]
end

function Covariant.plot_indicatrix!(ax, M::Manifold; spacing=1, radius=1, keep=Returns(true), color=DEFAULT_COLOR, kwargs...)
    G = lambdify(metric(M), M.coordinates)
    tangent = tangent_vector(M)
    if ax isa Axis3
        require_embedded(M, "plot_indicatrix! on an Axis3")
        points = Point3f[]
        for p in filter(keep, grid_points(M, spacing))
            base = base_point(M, p)
            for v in unit_circle_vectors(G(p), radius)
                push!(points, base + Point3f(tangent(p, v)...))
            end
            push!(points, Point3f(NaN))
        end
        return lines!(ax, points; color, linewidth=2, CURVE_DEPTH..., kwargs...)
    end
    polygons = [Point2f[Point2f(p[1] + v[1], p[2] + v[2]) for v in unit_circle_vectors(G(p), radius)] for p in filter(keep, grid_points(M, spacing))]
    return poly!(ax, polygons; color=(color, 0.35), strokecolor=color, strokewidth=1.5, kwargs...)
end

# Internal. The angles in [0, π) at which the quadratic form g(v, v) of a 2D metric vanishes, for v = (cos t, sin t)
function null_angles(g)
    q(t) = g[1, 1] * cos(t)^2 + 2g[1, 2] * cos(t) * sin(t) + g[2, 2] * sin(t)^2
    ts = range(0, π, 721)
    roots = Float64[]
    for k in 1:length(ts)-1
        a, b = ts[k], ts[k+1]
        qa, qb = q(a), q(b)
        qa == 0 && push!(roots, a)
        if qa * qb < 0
            for _ in 1:50
                m = (a + b) / 2
                q(a) * q(m) <= 0 ? (b = m) : (a = m)
            end
            push!(roots, (a + b) / 2)
        end
    end
    return roots, q
end

function Covariant.plot_lightcones!(ax, M::Manifold{2}; spacing=1, scale=1, timelike=:negative, color=DEFAULT_COLOR, kwargs...)
    G = lambdify(metric(M), M.coordinates)
    segments = Point2f[]
    wedges = Vector{Point2f}[]
    for p in grid_points(M, spacing)
        roots, q = null_angles(G(p))
        length(roots) == 2 || continue
        t1, t2 = roots
        o = Point2f(p...)
        dir(t) = Point2f(scale * cos(t), scale * sin(t))
        for t in (t1, t2)
            push!(segments, o - dir(t), o + dir(t))
        end
        # The timelike directions fill the pair of opposite wedges where g(v, v) has the timelike sign
        mid = (t1 + t2) / 2
        a, b = sign(q(mid)) == (timelike == :negative ? -1 : 1) ? (t1, t2) : (t2, t1 + π)
        push!(wedges, [o, o + dir(a), o + dir(b)], [o, o - dir(a), o - dir(b)])
    end
    poly!(ax, wedges; color=(color, 0.18), strokewidth=0)
    return linesegments!(ax, segments; color, linewidth=2, kwargs...)
end

function Covariant.plot_curvature_lines!(ax, M::Manifold, which::Integer; seeds, length=2.0, steps=300, kwargs...)
    require_embedded(M, "plot_curvature_lines!")
    which in (1, 2) || error("which must be 1 or 2, the smaller or larger principal curvature")
    ranges = plot_ranges(M)
    lo = [minimum(r) for r in ranges]
    hi = [maximum(r) for r in ranges]
    direction(x, previous) = begin
        d = Covariant.principal_curvatures(M, x).directions[which]
        sum(d .* previous) < 0 ? -d : d
    end
    h = length / steps
    trace(x0, d0) = begin
        xs = [collect(Float64, x0)]
        d = d0
        for _ in 1:steps
            x = xs[end]
            k1 = direction(x, d)
            k2 = direction(x + h / 2 * k1, k1)
            k3 = direction(x + h / 2 * k2, k2)
            k4 = direction(x + h * k3, k3)
            d = (k1 + 2k2 + 2k3 + k4) / 6
            xn = x + h * d
            all(lo .<= xn .<= hi) || break
            push!(xs, xn)
        end
        return xs
    end
    points = Point3f[]
    for seed in seeds
        d0 = Covariant.principal_curvatures(M, seed).directions[which]
        forward = trace(seed, d0)
        backward = trace(seed, -d0)
        for x in [reverse(backward[2:end]); forward]
            push!(points, base_point(M, x))
        end
        push!(points, Point3f(NaN))
    end
    defaults = (linewidth=2, color=:white, CURVE_DEPTH...)
    return lines!(ax, points; merge(defaults, kwargs)...)
end

function Covariant.plot_wavefronts!(ax, M::Manifold, fan::AbstractVector{Covariant.Trajectory}; every=10, colormap=:viridis, kwargs...)
    times = fan[1].times
    colorrange = (times[begin], times[end])
    plots = []
    for k in every+1:every:length(times)
        points = [base_point(M, f.positions[k]) for f in fan]
        push!(points, points[1])
        push!(plots, lines!(ax, points; color=fill(times[k], length(points)), colormap, colorrange, linewidth=2.5, curve_defaults(M)..., kwargs...))
    end
    return plots
end

end
