import 'dart:math';

// ==================================================
// The Web Machine X v0.3
// DART MODULE
// ==================================================

void display(dynamic value) {
  print(value);
}

void main() {
  display("==========================================");
  display("  The Web Machine X v0.3 - DART MODULE");
  display("==========================================");

  // ================================================
  // ENUMERATION
  // ================================================

  display("\n=== ENUMERATION ===");

  display("Circle: ${ShapeType.circle.index + 1}");
  display("Rectangle: ${ShapeType.rectangle.index + 1}");

  // ================================================
  // OBJECT CREATION
  // ================================================

  display("\n=== OBJECT-ORIENTED PROGRAMMING ===");

  List<Shape> shapes = [
    Circle(5),
    Rectangle(4, 6),
  ];

  // Polymorphism
  for (int i = 0; i < shapes.length; i++) {
    display("\nObject ${i + 1}");
    shapes[i].displayInfo();
  }

  // ================================================
  // BINARY AND HEXADECIMAL
  // ================================================

  display("\n=== BINARY AND HEXADECIMAL ===");

  List<int> values = [255, 42, 10, 16, 0];

  for (int value in values) {
    display("\nDecimal: $value");
    display("Binary: ${toBinary(value)}");
    display("Hexadecimal: ${toHexadecimal(value)}");
  }

  // ================================================
  // MATHEMATICAL OPERATIONS
  // ================================================

  display("\n=== MATHEMATICAL OPERATIONS ===");

  display("Square of 10: ${square(10)}");
  display("Factorial of 5: ${factorial(5)}");

  // ================================================
  // COMPLEXITY ANALYSIS
  // ================================================

  display("\n=== COMPLEXITY ANALYSIS ===");

  display("Circle area: O(1)");
  display("Circle perimeter: O(1)");
  display("Rectangle area: O(1)");
  display("Rectangle perimeter: O(1)");
  display("Binary conversion: O(log n)");
  display("Hexadecimal conversion: O(log n)");
  display("Square function: O(1)");
  display("Factorial: O(n) time, O(1) auxiliary space");
  display("Displaying n shapes: O(n)");

  display("\n==========================================");
  display("       DART MODULE COMPLETED");
  display("==========================================");
}

// ==================================================
// ENUMERATION
// ==================================================

enum ShapeType {
  circle,
  rectangle
}

// ==================================================
// ABSTRACTION AND INHERITANCE
// ==================================================

abstract class Shape {
  final ShapeType type;

  Shape(this.type);

  double area();
  double perimeter();

  void displayInfo() {
    display("Shape: ${type.name}");
    display("Area: ${area().toStringAsFixed(2)}");
    display("Perimeter: ${perimeter().toStringAsFixed(2)}");
  }
}

// ==================================================
// ENCAPSULATION AND INHERITANCE
// ==================================================

class Circle extends Shape {
  final double _radius;

  Circle(double radius)
      : _radius = radius,
        super(ShapeType.circle) {
    if (radius <= 0) {
      throw ArgumentError("Radius must be positive.");
    }
  }

  @override
  double area() {
    return pi * _radius * _radius;
  }

  @override
  double perimeter() {
    return 2 * pi * _radius;
  }
}

// ==================================================
// RECTANGLE CLASS
// ==================================================

class Rectangle extends Shape {
  final double _width;
  final double _height;

  Rectangle(double width, double height)
      : _width = width,
        _height = height,
        super(ShapeType.rectangle) {
    if (width <= 0 || height <= 0) {
      throw ArgumentError("Dimensions must be positive.");
    }
  }

  @override
  double area() {
    return _width * _height;
  }

  @override
  double perimeter() {
    return 2 * (_width + _height);
  }
}

// ==================================================
// BINARY CONVERSION
// ==================================================

String toBinary(int number) {
  if (number < 0) {
    throw ArgumentError("Number must be non-negative.");
  }

  return number.toRadixString(2);
}

// ==================================================
// HEXADECIMAL CONVERSION
// ==================================================

String toHexadecimal(int number) {
  if (number < 0) {
    throw ArgumentError("Number must be non-negative.");
  }

  return number.toRadixString(16).toUpperCase();
}

// ==================================================
// MATHEMATICAL FUNCTIONS
// ==================================================

double square(double number) {
  return number * number;
}

int factorial(int number) {
  if (number < 0) {
    throw ArgumentError("Number must be non-negative.");
  }

  int result = 1;

  for (int i = 2; i <= number; i++) {
    result *= i;
  }
  return result;
}
