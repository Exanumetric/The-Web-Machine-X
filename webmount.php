<?php
// ==================================================
// The Web Machine X v0.3
// PHP MODULE
// ==================================================

echo "==========================================\n";
echo "  The Web Machine X v0.3 - PHP MODULE\n";
echo "==========================================\n";

// ==================================================
// ENUMERATION
// ==================================================

enum ShapeType: int {
    case CIRCLE = 1;
    case RECTANGLE = 2;
}

echo "\n=== ENUMERATION ===\n";
echo "Circle: " . ShapeType::CIRCLE->value . "\n";
echo "Rectangle: " . ShapeType::RECTANGLE->value . "\n";

// ==================================================
// ABSTRACT BASE CLASS
// ==================================================

abstract class Shape {
    public function __construct(
        protected ShapeType $type
    ) {}
    abstract public function area(): float;
    abstract public function perimeter(): float;
    public function displayInfo(): void {
        echo "Shape: " . $this->type->name . "\n";
        echo "Area: " . round($this->area(), 2) . "\n";
        echo "Perimeter: " . round($this->perimeter(), 2) . "\n";
    }
}

// ==================================================
// INHERITANCE + ENCAPSULATION
// ==================================================

class Circle extends Shape {
    private float $radius;

    public function __construct(float $radius) {
        if ($radius <= 0) {
            throw new InvalidArgumentException(
                "Radius must be positive."
            );
        }

        parent::__construct(ShapeType::CIRCLE);
        $this->radius = $radius;
    }

    public function area(): float {
        return pi() * $this->radius ** 2;
    }

    public function perimeter(): float {
        return 2 * pi() * $this->radius;
    }
}

class Rectangle extends Shape {
    private float $width;
    private float $height;

    public function __construct(
        float $width,
        float $height
    ) {
        if ($width <= 0 || $height <= 0) {
            throw new InvalidArgumentException(
                "Dimensions must be positive."
            );
        }

        parent::__construct(ShapeType::RECTANGLE);
        $this->width = $width;
        $this->height = $height;
    }

    public function area(): float {
        return $this->width * $this->height;
    }

    public function perimeter(): float {
        return 2 * ($this->width + $this->height);
    }
}

// ==================================================
// POLYMORPHISM
// ==================================================

echo "\n=== OBJECT-ORIENTED PROGRAMMING ===\n";

$shapes = [
    new Circle(5),
    new Rectangle(4, 6)
];

foreach ($shapes as $index => $shape) {
    echo "\nObject " . ($index + 1) . "\n";
    $shape->displayInfo();
}

// ==================================================
// BINARY CONVERSION
// ==================================================

function toBinary(int $number): string {
    if ($number < 0) {
        throw new InvalidArgumentException(
            "Number must be non-negative."
        );
    }

    return decbin($number);
}

// ==================================================
// HEXADECIMAL CONVERSION
// ==================================================

function toHexadecimal(int $number): string {
    if ($number < 0) {
        throw new InvalidArgumentException(
            "Number must be non-negative."
        );
    }

    return strtoupper(dechex($number));
}

// ==================================================
// CONVERSION TESTS
// ==================================================

echo "\n=== BINARY AND HEXADECIMAL ===\n";

$values = [255, 42, 10, 16, 0];

foreach ($values as $value) {
    echo "\nDecimal: " . $value . "\n";
    echo "Binary: " . toBinary($value) . "\n";
    echo "Hexadecimal: " . toHexadecimal($value) . "\n";
}

// ==================================================
// MATHEMATICAL OPERATIONS
// ==================================================

echo "\n=== MATHEMATICAL OPERATIONS ===\n";

function square(float $number): float {
    return $number * $number;
}

function factorial(int $number): int {
    if ($number < 0) {
        throw new InvalidArgumentException(
            "Factorial requires a non-negative integer."
        );
    }

    $result = 1;

    for ($i = 2; $i <= $number; $i++) {
        $result *= $i;
    }

    return $result;
}

echo "Square of 10: " . square(10) . "\n";
echo "Factorial of 5: " . factorial(5) . "\n";

// ==================================================
// COMPLEXITY ANALYSIS
// ==================================================

echo "\n=== COMPLEXITY ANALYSIS ===\n";

echo "Circle area: O(1)\n";
echo "Circle perimeter: O(1)\n";
echo "Rectangle area: O(1)\n";
echo "Rectangle perimeter: O(1)\n";
echo "Binary conversion: O(log n)\n";
echo "Hexadecimal conversion: O(log n)\n";
echo "Square function: O(1)\n";
echo "Factorial: O(n) time, O(1) auxiliary space\n";
echo "Displaying n shapes: O(n)\n";

// ==================================================
// FINAL OUTPUT
// ==================================================

echo "\n==========================================\n";
echo "       PHP MODULE COMPLETED\n";
echo "==========================================\n";
?>
