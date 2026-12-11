import kotlin.math.PI

// 1. Enumeration
enum class ShapeType {
    CIRCLE,
    RECTANGLE
}

// 2. Abstract base class
abstract class Shape(
    val type: ShapeType
) {
    abstract fun area(): Double
    abstract fun perimeter(): Double

    fun displayInfo() {
        println("Shape: $type")
        println("Area: %.2f".format(area()))
        println("Perimeter: %.2f".format(perimeter()))
    }
}

// 3. Circle inherits Shape
class Circle(radius: Double) : Shape(ShapeType.CIRCLE) {

    // Encapsulation: private property
    private val radius: Double = radius.also {
        require(it > 0) { "Radius must be positive." }
    }

    override fun area(): Double {
        return PI * radius * radius
    }

    override fun perimeter(): Double {
        return 2 * PI * radius
    }
}

// 4. Rectangle inherits Shape
class Rectangle(width: Double, height: Double) :
    Shape(ShapeType.RECTANGLE) {

    private val width: Double = width.also {
        require(it > 0) { "Width must be positive." }
    }

    private val height: Double = height.also {
        require(it > 0) { "Height must be positive." }
    }

    override fun area(): Double {
        return width * height
    }

    override fun perimeter(): Double {
        return 2 * (width + height)
    }
}

// 5. Mathematical functions
fun square(number: Int): Int {
    return number * number
}

fun factorial(number: Int): Long {
    require(number >= 0) { "Number must be non-negative." }

    var result = 1L

    for (i in 2..number) {
        result *= i.toLong()
    }

    return result
}

// 6. Binary conversion
fun toBinary(number: Int): String {
    require(number >= 0) { "Number must be non-negative." }
    return number.toString(2)
}

// 7. Hexadecimal conversion
fun toHexadecimal(number: Int): String {
    require(number >= 0) { "Number must be non-negative." }
    return number.toString(16).uppercase()
}

// 8. Main program
fun main() {

    println("===== The Web Machine X v0.3 : KOTLIN =====")

    // Polymorphism: different subclasses through Shape references
    val shapes: List<Shape> = listOf(
        Circle(5.0),
        Rectangle(4.0, 6.0)
    )

    println("\n--- Shape Information ---")

    for ((index, shape) in shapes.withIndex()) {
        println("\nObject ${index + 1}")
        shape.displayInfo()
    }

    // Enumeration
    println("\n--- Enumeration ---")
    for (type in ShapeType.values()) {
        println("${type.name} = ${type.ordinal}")
    }

    // Mathematical operations
    println("\n--- Mathematics ---")
    println("Square of 8 = ${square(8)}")
    println("Factorial of 5 = ${factorial(5)}")

    // Number system conversions
    println("\n--- Binary and Hexadecimal ---")

    val numbers = listOf(255, 42, 10, 16, 0)

    for (number in numbers) {
        println(
            "$number -> Binary: ${toBinary(number)}, " +
            "Hexadecimal: ${toHexadecimal(number)}"
        )
    }

    // Complexity analysis
    println("\n--- Complexity Analysis ---")
    println("Area calculation: O(1)")
    println("Perimeter calculation: O(1)")
    println("Square function: O(1)")
    println("Factorial function: O(n)")
    println("Binary conversion: O(log n)")
    println("Hexadecimal conversion: O(log n)")
    println("Displaying n shapes: O(n)")

    println("\n===== PROGRAM COMPLETED =====")
}
