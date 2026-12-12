using Symbolics, Test, SparseArrays
using SymbolicUtils: unwrap, unwrap_const
@show VERSION pkgversion(Symbolics) pkgversion(Symbolics.SymbolicUtils)
function probe(f, n)
    println("#", n)
    try
        f()
    catch e
        showerror(stdout, e, catch_backtrace())
        println()
    end
    flush(stdout)
end
probe(1955) do
    @variables X[1:0,1:10] = Matrix{Float64}(undef,0,10)
    @show typeof(X) typeof(collect(X)) size(collect(X))
end
probe(855) do
    @variables x[1:2] i::Int
    @show x .~ x
    @show (x .~ x) isa AbstractVector{<:Equation}
    @show typeof(x .~ x) (x .~ x)[i] typeof((x .~ x)[1])
    @show typeof(unwrap(x .~ x)) Symbolics.symtype(unwrap(x .~ x))
end
probe(955) do
    @variables x
    @show binomial(x, Int64(3)) typeof(binomial(x, Int64(3))) which(binomial, (Num,Int64))
    @show invoke(binomial, Tuple{Number,Integer}, x, 3)
end
probe(1109) do
    @variables x
    p = 0.4 + 1.7im*x
    v = substitute(p, Dict(x => 0.2 + 1.0im))
    @show v typeof(v) real(v) imag(v)
    @show unwrap_const(unwrap(v))
end
a = Test.detect_ambiguities(Symbolics; recursive=true)
@show length(a)
foreach(println,a)

using Symbolics: Arr, symtype, scalarize
using SymbolicUtils: iscall, operation, arguments
probe("855 indexing") do
    @variables x[1:2] y[1:2] i::Int b[1:2]::Bool
    for v in (x .~ y, x .~ x, (~).(b), x .=> y)
        @show typeof(v) symtype(unwrap(v)) typeof(v[1]) typeof(v[i]) v[i] typeof(collect(v)) typeof(scalarize(v))
        @show iscall(v[1]) operation(v[1]) arguments(v[1])
    end
end
probe("1109 symtypes") do
    @variables x y a
    for val in (0.2+1.0im, im*y, y+im*a, 0.2)
        for p in (1.7x, x^2, 0.4+1.7x)
            z = unwrap(substitute(p, Dict(x=>val)))
            @show z symtype(z) real(z) imag(z)
        end
    end
end
probe("1955 storage") do
    @variables a[1:0,1:10] b[1:0]::Complex c[1:0]::String
    for x in (a,b,c,Arr(sparse([1],[2],[4.0],5,5)), Arr(fill(3.0)),Arr(spzeros(0,5)))
        @show typeof(x) typeof(collect(x)) typeof(collect(unwrap(x)))
    end
end

for n in (1955, 855, 1109)
    probe(n) do
        include("t$n.jl")
    end
end
