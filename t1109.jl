@testset "Complex substitution in a polynomial (#1109)" begin
    @variables x y
    p = 0.4 + 1.7im * x
    v = 0.2 + 1.0im
    expected = 0.4 + 1.7im * v
    for fold in (Val(false), Val(true))
        r = substitute(p, Dict(x => v); fold)
        @test r isa Complex{Num}
        @test unwrap_const(unwrap(real(r))) == real(expected)
        @test unwrap_const(unwrap(imag(r))) == imag(expected)
        @test unwrap_const(unwrap(r)) == expected
    end
    q = (2 + 3im) * x + 1
    @test unwrap_const(unwrap(substitute(q, x => 3 + 4im))) == -5 + 17im
    @test isequal(unwrap_const(unwrap(substitute(x + im * y, Dict(x => -0.0, y => -0.0)))), complex(-0.0, -0.0))
    @test substitute(x + 1, x => v) isa Num
    @test substitute([x, y], x => v) isa Vector{Num}
end
