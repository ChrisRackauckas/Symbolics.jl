@testset "Collecting empty symbolic arrays (#1955)" begin
    @variables X[1:0, 1:10] = Matrix{Float64}(undef, 0, 10)
    @variables y[1:0] z[1:3, 1:0]::Complex
    @test collect(X) isa Matrix{Num}
    @test size(collect(X)) == (0, 10)
    @test collect(y) isa Vector{Num}
    @test collect(z) isa Matrix{Complex{Num}}
    @test size(collect(z)) == (3, 0)

    # A typed dense destination would also densify sparse inputs.
    S = sparse([1], [2], [3.0], 5, 5)
    @test issparse(collect(Arr(S)))
    @test issparse(collect(Arr(S[1:0, :])))
    @variables a[1:2] b[1:2]
    @test collect(a .=> b) isa Vector{<:Pair}
    @test collect(a .~ b) isa Vector{Equation}
end
