isdefined(@__MODULE__, :_helpers_loaded) || include(joinpath(@__DIR__, "..", "helpers.jl"))

"""
Examples from the docs page reference/CoordinateChanges #transform
"""
function ref_coordinate_changes_transform()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex result begin
        # A radial vector field is (r, 0) in polar coordinates
        @variables x y
        polar = (sqrt(x^2 + y^2), atan(y, x))

        X = Tensor([x, y])
        transform(X, (x, y), polar, simple=true)
        # Docs output:
        #   (1, 0)-Tensor
        #   Num[sqrt(x^2 + y^2), 0]
    end
    @ex result begin
        # The Euclidean metric in polar coordinates, at each point (x, y)
        g = Tensor([1 0; 0 1], :co, :co)
        transform(g, (x, y), polar, simple=true)
        # Docs output:
        #   (0, 2)-Tensor
        #   Num[1 0; 0 x^2 + y^2]
    end
    @ex result begin
        # Written in the new coordinates u = x + y, v = x - y
        @variables u v
        shear = (x + y, x - y)
        back = ((u + v) / 2, (u - v) / 2)

        transform(g, (x, y), shear, to=(u, v), inverse=back, simple=true)
        # Docs output:
        #   (0, 2)-Tensor
        #   Num[1//2 0; 0 1//2]
    end
    @ex result begin
        # Covectors use the inverse Jacobian: dx = (du + dv) / 2
        dx = Tensor([1, 0]')
        transform(dx, (x, y), shear, to=(u, v), inverse=back, simple=true)
        # Docs output:
        #   (0, 1)-Tensor
        #   Num[1//2, 1//2]
    end
    @ex result begin
        # The trace and determinant of a (1, 1)-tensor are the same in every chart
        L = Tensor([2 -1; 5 3])
        Lp = transform(L, (x, y), shear, simple=true)
        tr(Lp), det(Lp)
        # Docs output:
        #   (5, 11)
    end
    @throws begin
        # The new coordinates must match the old ones in number
        transform(X, (x, y), (x, y, x))
        # Docs output:
        #   ERROR: A coordinate change needs as many new coordinates as old ones, but there are 2 old and 3 new
    end
    return fig
end

"""
Examples from the docs page reference/CoordinateChanges #transform-basis
"""
function ref_coordinate_changes_transform_basis()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex result begin
        # The Cartesian basis in the sheared coordinates
        @variables x y
        shear = (x + y, x - y)
        e = Basis([Tensor([1, 0]), Tensor([0, 1])])
        transform(e, (x, y), shear, simple=true)
        # Docs output:
        #   (1, 0)-Basis
        #   Num[1//2, 1//2]
        #   Num[1//2, -1//2]
    end
    @ex result begin
        # The polar basis vectors at points of the plane: e_r keeps its length and e_θ grows with r
        @variables x y r θ
        polar = (sqrt(x^2 + y^2), atan(y, x))
        e = transform(Basis([Tensor([1, 0]), Tensor([0, 1])]), (x, y), polar;
            to=(r, θ), inverse=(r*cos(θ), r*sin(θ)))

        e_r, e_θ = lambdify(e.elements[1], (r, θ)), lambdify(e.elements[2], (r, θ))
        e_r((2.0, π/4)), e_θ((2.0, π/4))
        # Docs output:
        #   ([0.7071067811865476, 0.7071067811865475], [-1.414213562373095, 1.4142135623730951])
    end
    return fig
end

"""
Examples from the docs page reference/CoordinateChanges
"""
function ref_coordinate_changes()
    (; θ, φ, embedding, θs, φs, M, fig, ax3) = _plot_context()
    @ex result begin
        # The sphere's metric in stereographic coordinates (X, Y), which are tan(θ/2) times (cos φ, sin φ)
        sphere(a, b) = [cos(b)*sin(a), sin(b)*sin(a), cos(a)]
        S = Manifold((θ, φ), sphere; ranges=(range(0, π, 40), range(0, 2π, 40)))

        @variables X Y
        stereo = (tan(θ/2)*cos(φ), tan(θ/2)*sin(φ))
        back = (2atan(sqrt(X^2 + Y^2)), atan(Y, X))
        g = transform(S.metric, (θ, φ), stereo; to=(X, Y), inverse=back)

        # At the point (1, 0.5) it is a multiple of the identity, 4 / (1 + X² + Y²)²
        round.(lambdify(g, (X, Y))((1.0, 0.5)), digits=4)
        # Docs output:
        #   2×2 Matrix{Float64}:
        #    0.7901  0.0
        #    0.0     0.7901
    end
    @ex result begin
        4 / (1 + 1.0^2 + 0.5^2)^2
        # Docs output:
        #   0.7901234567901234
    end
    @ex begin
        # Where the chart sits on the sphere, with its basis vectors e_X (blue) and e_Y (orange)
        stereographic(p, q) = [2p, 2q, 1 - p^2 - q^2] / (p^2 + q^2 + 1)
        E = Manifold((X, Y), stereographic; ranges=(range(-4, 4, 120), range(-4, 4, 120)))

        plot_surface!(ax3, E)
        for c in -1.5:0.5:1.5
            plot_path!(ax3, E, t -> [c, t], range(-8, 8, 400), linewidth=2)
            plot_path!(ax3, E, t -> [t, c], range(-8, 8, 400), linewidth=2)
        end
        points = [[p, q] for p in -1:0.5:1 for q in -1:0.5:1]
        plot_vectors!(ax3, E, points, [Tensor([1.0, 0.0]) for _ in points], lengthscale=0.25)
        plot_vectors!(ax3, E, points, [Tensor([0.0, 1.0]) for _ in points], lengthscale=0.25)
    end
    @ex result begin
        # A shear of the torus's angles, (s, t) = (θ + φ, φ), preserves its area: the determinant of the metric is the same
        torus(a, b) = [(2 + cos(a))*cos(b), (2 + cos(a))*sin(b), sin(a)]
        T = Manifold((θ, φ), torus; ranges=(range(0, 2π, 40), range(0, 2π, 40)))

        @variables s t
        h = transform(T.metric, (θ, φ), (θ + φ, φ); to=(s, t), inverse=(s - t, t))

        det(lambdify(T.metric, (θ, φ))((0.7, 1.1))), det(lambdify(h, (s, t))((1.8, 1.1)))
        # Docs output:
        #   (7.644352320588076, 7.644352320588075)
    end
    return fig
end
