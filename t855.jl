@testset "Broadcasted equations (#855)" begin
    @variables x[1:2] y[1:2] A[1:2, 1:2] i::Int b[1:2]::Bool t
    eqs = x .~ x
    @test eqs isa AbstractVector{Equation}
    @test eqs[1] isa Equation
    @test isequal(eqs[1], x[1] ~ x[1])
    @test isequal((x .~ y)[i], x[i] ~ y[i])
    @test isequal(collect(eqs), [x[j] ~ x[j] for j in 1:2])
    @test (A .~ 3t) isa AbstractMatrix{Equation}
    @test isequal((A .~ 3t)[2, 1], A[2, 1] ~ 3t)
    D = Differential(t)
    @test isequal(collect(D.(x) .~ x), [D(x[j]) ~ x[j] for j in 1:2])
    @test (A ~ A) isa Equation
    @test (~).(b) isa Arr
    @test isequal((~).(b)[i], ~b[i])
end
