open System

// ==================================================
// ENUMERATION
// ==================================================

type ShapeType =
    | Circle = 1
    | Rectangle = 2

// ==================================================
// ABSTRACTION, INHERITANCE, AND ENCAPSULATION
// ==================================================

[<AbstractClass>]
type Shape(shapeType: ShapeType) =
    member this.Type = shapeType

    abstract member Area: unit -> float
    abstract member Perimeter: unit -> float

    member this.DisplayInfo() =
        printfn "Shape: %A" this.Type
        printfn "Area: %.2f" (this.Area())
        printfn "Perimeter: %.2f" (this.Perimeter())

and Circle(radius: float) =
    inherit Shape(ShapeType.Circle)

    do
        if radius <= 0.0 then
            invalidArg "radius" "Radius must be positive."

    member private this.Radius = radius

    override this.Area() =
        Math.PI * this.Radius * this.Radius

    override this.Perimeter() =
        2.0 * Math.PI * this.Radius

and Rectangle(width: float, height: float) =
    inherit Shape(ShapeType.Rectangle)

    do
        if width <= 0.0 || height <= 0.0 then
            invalidArg "dimensions" "Dimensions must be positive."

    member private this.Width = width
    member private this.Height = height

    override this.Area() =
        this.Width * this.Height

    override this.Perimeter() =
        2.0 * (this.Width + this.Height)

// ==================================================
// CONVERSION AND MATHEMATICAL FUNCTIONS
// ==================================================

let toBinary (number: int) : string =
    if number < 0 then
        invalidArg "number" "Number must be non-negative."

    Convert.ToString(number, 2)

let toHexadecimal (number: int) : string =
    if number < 0 then
        invalidArg "number" "Number must be non-negative."

    number.ToString("X")

let square (number: int) : int =
    number * number

let factorial (number: int) : int =
    if number < 0 then
        invalidArg "number" "Number must be non-negative."

    let mutable result = 1

    for i in 2 .. number do
        result <- result * i

    result

let display (value: string) =
    printfn "%s" value

// ==================================================
// PROGRAM ENTRY POINT
// ==================================================

let infomount () =
    display "=========================================="
    display "    The Web Machine X v0.3 - F# MODULE"
    display "=========================================="

    display "\n=== ENUMERATION ==="
    printfn "Circle: %d" (int ShapeType.Circle)
    printfn "Rectangle: %d" (int ShapeType.Rectangle)

    display "\n=== OBJECT-ORIENTED PROGRAMMING ==="

    let shapes: Shape list =
        [
            Circle(5.0) :> Shape
            Rectangle(4.0, 6.0) :> Shape
        ]

    shapes
    |> List.iteri (fun index shape ->
        printfn "\nObject %d" (index + 1)
        shape.DisplayInfo()
    )

    display "\n=== BINARY AND HEXADECIMAL ==="

    let values = [255; 42; 10; 16; 0]

    values
    |> List.iter (fun value ->
        printfn "\nDecimal: %d" value
        printfn "Binary: %s" (toBinary value)
        printfn "Hexadecimal: %s" (toHexadecimal value)
    )

    display "\n=== MATHEMATICAL OPERATIONS ==="
    printfn "Square of 10: %d" (square 10)
    printfn "Factorial of 5: %d" (factorial 5)

    display "\n=== PATTERN MATCHING ==="

    let describeShape shapeType =
        match shapeType with
        | ShapeType.Circle -> "Circular shape"
        | ShapeType.Rectangle -> "Four-sided shape"
        | _ -> "Unknown shape"

    printfn "%s" (describeShape ShapeType.Circle)
    printfn "%s" (describeShape ShapeType.Rectangle)

    display "\n=== COMPLEXITY ANALYSIS ==="
    display "Circle area: O(1)"
    display "Circle perimeter: O(1)"
    display "Rectangle area: O(1)"
    display "Rectangle perimeter: O(1)"
    display "Binary conversion: O(log n)"
    display "Hexadecimal conversion: O(log n)"
    display "Square function: O(1)"
    display "Factorial: O(n) time, O(1) auxiliary space"
    display "Displaying n shapes: O(n)"

    display "\n=========================================="
    display "       F# MODULE COMPLETED"
    display "=========================================="
infomount ()
