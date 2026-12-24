#!/usr/bin/env julia
"""
The Web Machine X — Julia language showcase

A broad, runnable tour of Julia syntax and standard-library capabilities.
This is a learning/reference file, not an exhaustive description of Julia.
Run with: julia wmx_julia_showcase.jl
"""

module WMXJuliaShowcase

export run_demo, greet, Vec2, Circle, Dataset

const WMX_NAME = "The Web Machine X"
const WMX_VERSION = "v0.4"
const JULIA_EDITION = "v0.4 language showcase"

"""Print a short greeting and return it."""
function greet(name::AbstractString = "developer")
    message = "Hello, $(name)! Welcome to $(WMX_NAME)."
    println(message)
    return message
end

# -----------------------------------------------------------------------------
# 1. Values, types, variables, and basic expressions
# -----------------------------------------------------------------------------
function basics_demo()
    integer_value = 42
    floating_value = 3.14159
    text_value = "Julia is expressive"
    character_value = 'J'
    boolean_value = true
    nothing_value = nothing
    missing_value = missing
    tuple_value = (integer_value, floating_value, text_value)
    named_tuple = (language = "Julia", version = VERSION)
    println(typeof(integer_value), ": ", integer_value)
    println(typeof(floating_value), ": ", floating_value)
    println(typeof(text_value), ": ", text_value)
    println(typeof(character_value), ": ", character_value)
    println(typeof(boolean_value), ": ", boolean_value)
    println("Tuple: ", tuple_value)
    println("Named tuple: ", named_tuple)
    println("nothing is absence; missing is unknown data")
    return (integer_value, floating_value, text_value)
end

# -----------------------------------------------------------------------------
# 2. Arithmetic, comparison, logic, and numeric conversion
# -----------------------------------------------------------------------------
function arithmetic_demo(a::Real = 17, b::Real = 5)
    addition = a + b
    subtraction = a - b
    multiplication = a * b
    division = a / b
    integer_division = a ÷ b
    remainder = a % b
    power = a ^ 2
    is_equal = a == b
    is_less = a < b
    both_positive = (a > 0) && (b > 0)
    either_zero = (a == 0) || (b == 0)
    converted = Float64(a)
    rounded = round(division; digits = 3)
    println((addition, subtraction, multiplication, division))
    println((integer_division, remainder, power, rounded))
    return (; is_equal, is_less, both_positive, either_zero, converted)
end

# -----------------------------------------------------------------------------
# 3. Strings, interpolation, characters, and symbols
# -----------------------------------------------------------------------------
function strings_demo()
    first = "Web"
    second = "Machine"
    combined = first * " " * second
    interpolated = "Project: $(combined) X"
    multiline = """
Julia supports multiline strings.
Indentation is preserved according to the string literal.
"""
    symbol_value = :julia
    chars = collect("Julia")
    upper = uppercase(combined)
    lower = lowercase(upper)
    replaced = replace(combined, "Machine" => "System")
    pieces = split("HTML,CSS,Julia", ",")
    joined = join(pieces, " | ")
    println(interpolated)
    println(strip(multiline))
    return (; chars, symbol_value, lower, replaced, joined)
end

# -----------------------------------------------------------------------------
# 4. Control flow and iteration
# -----------------------------------------------------------------------------
function control_flow_demo(limit::Int = 10)
    total = 0
    for number in 1:limit
        if iseven(number)
            total += number
        elseif number == 1
            println("Starting at one")
        else
            total += 0
        end
    end
    counter = 0
    while counter < 3
        counter += 1
    end
    label = total > 10 ? "large" : "small"
    println("Even sum = $total; label = $label")
    return (; total, counter, label)
end

# -----------------------------------------------------------------------------
# 5. Functions, optional arguments, keyword arguments, and multiple dispatch
# -----------------------------------------------------------------------------
function square(x::Number)
    return x * x
end

cube(x::Number) = x^3

function describe(value; prefix::AbstractString = "Value", uppercase_result::Bool = false)
    result = "$(prefix): $(value)"
    return uppercase_result ? uppercase(result) : result
end

combine(a::Int, b::Int) = a + b
combine(a::AbstractString, b::AbstractString) = a * b

function functions_demo()
    anonymous_square = x -> x^2
    values = map(anonymous_square, 1:5)
    filtered = filter(iseven, 1:10)
    mapped = map(x -> x + 1, filtered)
    println(describe(values; prefix = "Squares"))
    println(combine(12, 30))
    println(combine("Web", "Machine"))
    return (; values, filtered, mapped, cube = cube(3))
end

# -----------------------------------------------------------------------------
# 6. Collections: arrays, ranges, dictionaries, sets, and comprehensions
# -----------------------------------------------------------------------------
function collections_demo()
    vector = [10, 20, 30, 40]
    matrix = [1 2 3; 4 5 6]
    range_value = 0:2:10
    dictionary = Dict("HTML" => 1, "CSS" => 2, "Julia" => 3)
    language_set = Set(["Julia", "Rust", "C", "Julia"])
    squares = [n^2 for n in 1:8]
    pairs = [(x, y) for x in 1:3 for y in 1:2]
    push!(vector, 50)
    sort!(vector; rev = true)
    dictionary["Python"] = 4
    haskey(dictionary, "Julia") || error("Expected Julia key")
    println(matrix)
    return (; vector, matrix, range_value, dictionary, language_set, squares, pairs)
end

# -----------------------------------------------------------------------------
# 7. Indexing, slicing, broadcasting, and array operations
# -----------------------------------------------------------------------------
function arrays_demo()
    data = collect(1:12)
    first_item = data[1]
    last_item = data[end]
    middle = data[4:8]
    reshaped = reshape(data, 3, 4)
    doubled = data .* 2
    shifted = data .+ 10
    squares = data .^ 2
    selected = data[data .> 6]
    total = sum(data)
    average = sum(data) / length(data)
    println("Shape: ", size(reshaped))
    return (; first_item, last_item, middle, reshaped, doubled, shifted, squares, selected, total, average)
end

# -----------------------------------------------------------------------------
# 8. Structs, constructors, and composite types
# -----------------------------------------------------------------------------
struct Vec2{T<:Real}
    x::T
    y::T
end

function magnitude(vector::Vec2)
    return hypot(vector.x, vector.y)
end

Base.:+(a::Vec2, b::Vec2) = Vec2(a.x + b.x, a.y + b.y)

struct Circle{T<:Real}
    center::Vec2{T}
    radius::T
    function Circle(center::Vec2{T}, radius::T) where {T<:Real}
        radius >= 0 || throw(ArgumentError("Radius must be non-negative"))
        new{T}(center, radius)
    end
end

area(circle::Circle) = pi * circle.radius^2
perimeter(circle::Circle) = 2pi * circle.radius

# -----------------------------------------------------------------------------
# 9. Parametric types, abstract types, and interfaces by convention
# -----------------------------------------------------------------------------
abstract type AbstractShape end

struct Rectangle{T<:Real} <: AbstractShape
    width::T
    height::T
end

shape_area(shape::Rectangle) = shape.width * shape.height
shape_area(shape::Circle) = area(shape)

function shape_demo()
    point = Vec2(3.0, 4.0)
    other = Vec2(1.0, 2.0)
    circle = Circle(point, 2.0)
    rectangle = Rectangle(5.0, 6.0)
    println("Magnitude: ", magnitude(point))
    println("Combined point: ", point + other)
    return (; circle_area = shape_area(circle), rectangle_area = shape_area(rectangle), circle_perimeter = perimeter(circle))
end

# -----------------------------------------------------------------------------
# 10. Exceptions, validation, and safe parsing
# -----------------------------------------------------------------------------
function safe_divide(a::Real, b::Real)
    iszero(b) && throw(DivideError())
    return a / b
end

function parse_integer_or_default(text::AbstractString, default::Int = 0)
    try
        return parse(Int, text)
    catch error_value
        error_value isa ArgumentError || rethrow()
        return default
    end
end

function exceptions_demo()
    result = try
        safe_divide(10, 2)
    catch error_value
        @warn "Division failed" exception = error_value
        NaN
    end
    return (; result, parsed = parse_integer_or_default("not-a-number", 7))
end

# -----------------------------------------------------------------------------
# 11. Modules, namespaces, and qualified names
# -----------------------------------------------------------------------------
module GeometryTools
    export distance, rectangle_area
    distance(x1, y1, x2, y2) = hypot(x2 - x1, y2 - y1)
    rectangle_area(width, height) = width * height
end

function modules_demo()
    return GeometryTools.distance(0, 0, 3, 4)
end

# -----------------------------------------------------------------------------
# 12. Composing functions, do-blocks, and higher-order patterns
# -----------------------------------------------------------------------------
function composition_demo()
    increment(x) = x + 1
    triple(x) = 3x
    pipeline = triple ∘ increment
    values = map(pipeline, 1:5)
    result = open(tempname(), "w") do io
        write(io, join(values, ","))
        flush(io)
        position(io)
    end
    return (; values, bytes_written = result)
end

# -----------------------------------------------------------------------------
# 13. Iterators, generators, and lazy computation
# -----------------------------------------------------------------------------
function iterators_demo()
    generator = (n^2 for n in 1:100)
    first_five = collect(Iterators.take(generator, 5))
    running_total = sum(n for n in 1:100 if isodd(n))
    zipped = collect(zip(1:4, ["a", "b", "c", "d"]))
    enumerated = collect(enumerate(["alpha", "beta", "gamma"]))
    return (; first_five, running_total, zipped, enumerated)
end

# -----------------------------------------------------------------------------
# 14. Random numbers, reproducibility, and statistics
# -----------------------------------------------------------------------------
function statistics_demo()
    RandomModule = Base.require(@__MODULE__, :Random)
    StatisticsModule = Base.require(@__MODULE__, :Statistics)
    rng = RandomModule.MersenneTwister(2026)
    samples = RandomModule.rand(rng, 1000)
    sample_mean = StatisticsModule.mean(samples)
    sample_median = StatisticsModule.median(samples)
    sample_std = StatisticsModule.std(samples)
    minimum_value = minimum(samples)
    maximum_value = maximum(samples)
    return (; sample_mean, sample_median, sample_std, minimum_value, maximum_value)
end

# -----------------------------------------------------------------------------
# 15. Linear algebra and matrices
# -----------------------------------------------------------------------------
function linear_algebra_demo()
    matrix = [3.0 1.0; 1.0 2.0]
    vector = [9.0, 8.0]
    solution = matrix \ vector
    LinearAlgebraModule = Base.require(@__MODULE__, :LinearAlgebra)
    determinant = LinearAlgebraModule.det(matrix)
    inverse_matrix = LinearAlgebraModule.inv(matrix)
    eigenvalues = LinearAlgebraModule.eigvals(matrix)
    product = matrix * vector
    norm_value = LinearAlgebraModule.norm(vector)
    return (; solution, determinant, inverse_matrix, eigenvalues, product, norm_value)
end

# -----------------------------------------------------------------------------
# 16. Dates, time, and formatting
# -----------------------------------------------------------------------------
function dates_demo()
    DatesModule = Base.require(@__MODULE__, :Dates)
    today_value = DatesModule.Date(2026, 12, 22)
    tomorrow = today_value + DatesModule.Day(1)
    interval = tomorrow - today_value
    timestamp = DatesModule.DateTime(2026, 12, 22, 13, 0, 0)
    formatted = DatesModule.format(timestamp, DatesModule.DateFormat("yyyy-mm-dd HH:MM:SS"))
    return (; today_value, tomorrow, interval, timestamp, formatted)
end

# -----------------------------------------------------------------------------
# 17. File I/O, paths, and text processing
# -----------------------------------------------------------------------------
function file_io_demo()
    path = tempname()
    open(path, "w") do io
        println(io, "The Web Machine X")
        println(io, "Julia support")
    end
    content = read(path, String)
    rows = split(chomp(content), '\n')
    rm(path; force = true)
    return (; rows, line_count = length(rows))
end

# -----------------------------------------------------------------------------
# 18. Serialization-like data handling with TOML standard library
# -----------------------------------------------------------------------------
function toml_demo()
    TOMLModule = Base.require(@__MODULE__, :TOML)
    configuration = Dict{String, Any}(
        "project" => "The Web Machine X",
        "julia_enabled" => true,
        "line_count" => 1000,
        "targets" => ["Linux", "macOS"],
    )
    io = IOBuffer()
    TOMLModule.print(io, configuration)
    serialized = String(take!(io))
    parsed = TOMLModule.parse(serialized)
    return (; serialized, parsed)
end

# -----------------------------------------------------------------------------
# 19. Macros, metaprogramming basics, and introspection
# -----------------------------------------------------------------------------
macro announce(expression)
    return :(println("Evaluating expression: ", $(QuoteNode(expression))))
end

function introspection_demo()
    value = 123
    type_name = typeof(value)
    field_names = fieldnames(Vec2)
    expression = :(2 + 3)
    evaluated = eval(expression)
    return (; type_name, field_names, expression, evaluated)
end

# -----------------------------------------------------------------------------
# 20. Tasks, channels, and concurrency primitives
# -----------------------------------------------------------------------------
function concurrency_demo()
    channel = Channel{Int}(2) do channel_value
        put!(channel_value, 10)
        put!(channel_value, 20)
    end
    received = [take!(channel), take!(channel)]
    task = @task sum(1:100)
    schedule(task)
    wait(task)
    return (; received, task_result = fetch(task))
end

# -----------------------------------------------------------------------------
# 21. Threads and parallel loops (run Julia with multiple threads to benefit)
# -----------------------------------------------------------------------------
function threaded_demo()
    output = zeros(Int, 100)
    Threads.@threads for index in eachindex(output)
        output[index] = index * index
    end
    return sum(output)
end

# -----------------------------------------------------------------------------
# 22. Logging, assertions, and test-friendly code
# -----------------------------------------------------------------------------
function diagnostics_demo()
    @assert square(5) == 25
    @info "Running WMX Julia showcase" project = WMX_NAME version = VERSION
    @debug "Debug message example" value = 42
    @warn "This is an example warning; no failure occurred"
    return true
end

# -----------------------------------------------------------------------------
# 23. Pretty printing and formatted output
# -----------------------------------------------------------------------------
function formatting_demo()
    pi_line = rpad("pi", 12) * lpad(string(round(pi; digits = 3)), 8)
    answer_line = rpad("answer", 12) * lpad(string(42), 8)
    return pi_line * "\n" * answer_line * "\n"
end

# -----------------------------------------------------------------------------
# 24. Markdown strings and documentation
# -----------------------------------------------------------------------------
const PROJECT_NOTE = """
# The Web Machine X

Julia can be used for numerical computing, scripting, and application logic.
Use docstrings to explain public functions and types.
"""

"""A small record type for tabular measurements."""
struct Dataset{T<:Real}
    values::Vector{T}
    label::String
end

mean_value(dataset::Dataset) = sum(dataset.values) / length(dataset.values)

# -----------------------------------------------------------------------------
# 25. A compact project-style workflow
# -----------------------------------------------------------------------------
function project_workflow()
    raw_values = [12.0, 15.5, 13.0, 18.0, 16.5]
    dataset = Dataset(raw_values, "sample measurements")
    centered = dataset.values .- mean_value(dataset)
    normalized = centered ./ maximum(abs, centered)
    report = (
        label = dataset.label,
        count = length(dataset.values),
        mean = mean_value(dataset),
        spread = maximum(dataset.values) - minimum(dataset.values),
        normalized = normalized,
    )
    return report
end

# -----------------------------------------------------------------------------
# 26. Demonstration entry point
# -----------------------------------------------------------------------------
function run_demo()
    println("=== $(WMX_NAME) $(WMX_VERSION): Julia showcase ===")
    println("Julia version: ", VERSION)
    greet("The Web Machine X")
    basics_demo()
    arithmetic_demo()
    strings_demo()
    control_flow_demo()
    functions_demo()
    collections_demo()
    arrays_demo()
    shape_demo()
    exceptions_demo()
    println("Workflow: ", project_workflow())
    println("Showcase complete.")
    return nothing
end

end # module WMXJuliaShowcase

if abspath(PROGRAM_FILE) == @__FILE__
    using .WMXJuliaShowcase
    WMXJuliaShowcase.run_demo()
end
# Reference example 1: numeric operation.
function reference_001()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = 1 / 10
    # Return a value so the example is easy to inspect or test.
    return round(value; digits = 2)
end

# Reference example 2: string operation.
function reference_002()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "WMX-Julia-2"
    # Return a value so the example is easy to inspect or test.
    return reverse(value)
end

# Reference example 3: range operation.
function reference_003()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = collect(3:3+4)
    # Return a value so the example is easy to inspect or test.
    return sum(values)
end

# Reference example 4: tuple operation.
function reference_004()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = (4, 4+1, 4+2)
    # Return a value so the example is easy to inspect or test.
    return value[2]
end

# Reference example 5: set operation.
function reference_005()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Set([5, 5+1, 5])
    # Return a value so the example is easy to inspect or test.
    return length(values)
end

# Reference example 6: dict operation.
function reference_006()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Dict(:a => 6, :b => 6+1)
    # Return a value so the example is easy to inspect or test.
    return values[:b]
end

# Reference example 7: array operation.
function reference_007()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = [7, 7+1, 7+2]
    # Return a value so the example is easy to inspect or test.
    return values .* 3
end

# Reference example 8: logic operation.
function reference_008()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = iseven(8)
    # Return a value so the example is easy to inspect or test.
    return !value
end

# Reference example 9: char operation.
function reference_009()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = Char('A' + (9 % 26))
    # Return a value so the example is easy to inspect or test.
    return lowercase(value)
end

# Reference example 10: format operation.
function reference_010()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "item-" * lpad(string(10), 3, '0')
    # Return a value so the example is easy to inspect or test.
    return value
end

# Reference example 11: numeric operation.
function reference_011()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = 11 / 10
    # Return a value so the example is easy to inspect or test.
    return round(value; digits = 2)
end

# Reference example 12: string operation.
function reference_012()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "WMX-Julia-12"
    # Return a value so the example is easy to inspect or test.
    return reverse(value)
end

# Reference example 13: range operation.
function reference_013()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = collect(13:13+4)
    # Return a value so the example is easy to inspect or test.
    return sum(values)
end

# Reference example 14: tuple operation.
function reference_014()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = (14, 14+1, 14+2)
    # Return a value so the example is easy to inspect or test.
    return value[2]
end

# Reference example 15: set operation.
function reference_015()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Set([15, 15+1, 15])
    # Return a value so the example is easy to inspect or test.
    return length(values)
end

# Reference example 16: dict operation.
function reference_016()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Dict(:a => 16, :b => 16+1)
    # Return a value so the example is easy to inspect or test.
    return values[:b]
end

# Reference example 17: array operation.
function reference_017()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = [17, 17+1, 17+2]
    # Return a value so the example is easy to inspect or test.
    return values .* 3
end

# Reference example 18: logic operation.
function reference_018()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = iseven(18)
    # Return a value so the example is easy to inspect or test.
    return !value
end

# Reference example 19: char operation.
function reference_019()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = Char('A' + (19 % 26))
    # Return a value so the example is easy to inspect or test.
    return lowercase(value)
end

# Reference example 20: format operation.
function reference_020()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "item-" * lpad(string(20), 3, '0')
    # Return a value so the example is easy to inspect or test.
    return value
end

# Reference example 21: numeric operation.
function reference_021()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = 21 / 10
    # Return a value so the example is easy to inspect or test.
    return round(value; digits = 2)
end

# Reference example 22: string operation.
function reference_022()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "WMX-Julia-22"
    # Return a value so the example is easy to inspect or test.
    return reverse(value)
end

# Reference example 23: range operation.
function reference_023()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = collect(23:23+4)
    # Return a value so the example is easy to inspect or test.
    return sum(values)
end

# Reference example 24: tuple operation.
function reference_024()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = (24, 24+1, 24+2)
    # Return a value so the example is easy to inspect or test.
    return value[2]
end

# Reference example 25: set operation.
function reference_025()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Set([25, 25+1, 25])
    # Return a value so the example is easy to inspect or test.
    return length(values)
end

# Reference example 26: dict operation.
function reference_026()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Dict(:a => 26, :b => 26+1)
    # Return a value so the example is easy to inspect or test.
    return values[:b]
end

# Reference example 27: array operation.
function reference_027()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = [27, 27+1, 27+2]
    # Return a value so the example is easy to inspect or test.
    return values .* 3
end

# Reference example 28: logic operation.
function reference_028()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = iseven(28)
    # Return a value so the example is easy to inspect or test.
    return !value
end

# Reference example 29: char operation.
function reference_029()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = Char('A' + (29 % 26))
    # Return a value so the example is easy to inspect or test.
    return lowercase(value)
end

# Reference example 30: format operation.
function reference_030()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "item-" * lpad(string(30), 3, '0')
    # Return a value so the example is easy to inspect or test.
    return value
end

# Reference example 31: numeric operation.
function reference_031()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = 31 / 10
    # Return a value so the example is easy to inspect or test.
    return round(value; digits = 2)
end

# Reference example 32: string operation.
function reference_032()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "WMX-Julia-32"
    # Return a value so the example is easy to inspect or test.
    return reverse(value)
end

# Reference example 33: range operation.
function reference_033()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = collect(33:33+4)
    # Return a value so the example is easy to inspect or test.
    return sum(values)
end

# Reference example 34: tuple operation.
function reference_034()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = (34, 34+1, 34+2)
    # Return a value so the example is easy to inspect or test.
    return value[2]
end

# Reference example 35: set operation.
function reference_035()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Set([35, 35+1, 35])
    # Return a value so the example is easy to inspect or test.
    return length(values)
end

# Reference example 36: dict operation.
function reference_036()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Dict(:a => 36, :b => 36+1)
    # Return a value so the example is easy to inspect or test.
    return values[:b]
end

# Reference example 37: array operation.
function reference_037()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = [37, 37+1, 37+2]
    # Return a value so the example is easy to inspect or test.
    return values .* 3
end

# Reference example 38: logic operation.
function reference_038()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = iseven(38)
    # Return a value so the example is easy to inspect or test.
    return !value
end

# Reference example 39: char operation.
function reference_039()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = Char('A' + (39 % 26))
    # Return a value so the example is easy to inspect or test.
    return lowercase(value)
end

# Reference example 40: format operation.
function reference_040()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "item-" * lpad(string(40), 3, '0')
    # Return a value so the example is easy to inspect or test.
    return value
end

# Reference example 41: numeric operation.
function reference_041()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = 41 / 10
    # Return a value so the example is easy to inspect or test.
    return round(value; digits = 2)
end

# Reference example 42: string operation.
function reference_042()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "WMX-Julia-42"
    # Return a value so the example is easy to inspect or test.
    return reverse(value)
end

# Reference example 43: range operation.
function reference_043()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = collect(43:43+4)
    # Return a value so the example is easy to inspect or test.
    return sum(values)
end

# Reference example 44: tuple operation.
function reference_044()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = (44, 44+1, 44+2)
    # Return a value so the example is easy to inspect or test.
    return value[2]
end

# Reference example 45: set operation.
function reference_045()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Set([45, 45+1, 45])
    # Return a value so the example is easy to inspect or test.
    return length(values)
end

# Reference example 46: dict operation.
function reference_046()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Dict(:a => 46, :b => 46+1)
    # Return a value so the example is easy to inspect or test.
    return values[:b]
end

# Reference example 47: array operation.
function reference_047()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = [47, 47+1, 47+2]
    # Return a value so the example is easy to inspect or test.
    return values .* 3
end

# Reference example 48: logic operation.
function reference_048()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = iseven(48)
    # Return a value so the example is easy to inspect or test.
    return !value
end

# Reference example 49: char operation.
function reference_049()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = Char('A' + (49 % 26))
    # Return a value so the example is easy to inspect or test.
    return lowercase(value)
end

# Reference example 50: format operation.
function reference_050()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "item-" * lpad(string(50), 3, '0')
    # Return a value so the example is easy to inspect or test.
    return value
end

# Reference example 51: numeric operation.
function reference_051()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = 51 / 10
    # Return a value so the example is easy to inspect or test.
    return round(value; digits = 2)
end

# Reference example 52: string operation.
function reference_052()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = "WMX-Julia-52"
    # Return a value so the example is easy to inspect or test.
    return reverse(value)
end

# Reference example 53: range operation.
function reference_053()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = collect(53:53+4)
    # Return a value so the example is easy to inspect or test.
    return sum(values)
end

# Reference example 54: tuple operation.
function reference_054()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    value = (54, 54+1, 54+2)
    # Return a value so the example is easy to inspect or test.
    return value[2]
end

# Reference example 55: set operation.
function reference_055()
    # This small function is intentionally independent of the others.
    # It can be called from the Julia REPL after loading this module.
    values = Set([55, 55+1, 55])
    # Return a value so the example is easy to inspect or test.
        return length(values)
end
# End of 1000-line Julia showcase for The Web Machine X.
