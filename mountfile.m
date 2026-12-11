% ==================================================
% The Web Machine X v0.3
% GNU OCTAVE MODULE
% ==================================================

clc;
disp("==========================================");
disp(" The Web Machine X v0.3 - OCTAVE MODULE");
disp("==========================================");

% ==================================================
% ENUMERATION
% ==================================================

SHAPE_CIRCLE = 1;
SHAPE_RECTANGLE = 2;

disp(" ");
disp("=== ENUMERATION ===");

disp(["Circle type: ", num2str(SHAPE_CIRCLE)]);
disp(["Rectangle type: ", num2str(SHAPE_RECTANGLE)]);

% ==================================================
% ENCAPSULATION
% Private-like data is kept inside a structure.
% Access is provided through functions.
% ==================================================

function result = createCircle(radius)
    if radius <= 0
        error("Radius must be positive.");
    end

    result.radius = radius;
    result.type = 1;
    result.area = @() pi * radius^2;
    result.perimeter = @() 2 * pi * radius;
end

function result = createRectangle(width, height)
    if width <= 0 || height <= 0
        error("Dimensions must be positive.");
    end

    result.width = width;
    result.height = height;
    result.type = 2;
    result.area = @() width * height;
    result.perimeter = @() 2 * (width + height);
end

% ==================================================
% INHERITANCE AND POLYMORPHISM
% Shared shape interface:
% Circle and Rectangle provide their own operations.
% ==================================================

function displayShape(shape)
    disp(["Shape type: ", num2str(shape.type)]);
    disp(["Area: ", num2str(shape.area())]);
    disp(["Perimeter: ", num2str(shape.perimeter())]);
end

% ==================================================
% BINARY CONVERSION
% ==================================================

function binary = toBinary(number)

    if ~isscalar(number) || ~isreal(number) || ...
       ~isfinite(number) || number < 0 || ...
       number ~= fix(number)
        error("Input must be a non-negative integer.");
    end

    if number == 0
        binary = "0";
        return;
    end

    binary = "";

    while number > 0
        remainder = mod(number, 2);
        binary = [num2str(remainder), binary];
        number = floor(number / 2);
    end
end

% ==================================================
% HEXADECIMAL CONVERSION
% ==================================================

function hexadecimal = toHexadecimal(number)

    if ~isscalar(number) || ~isreal(number) || ...
       ~isfinite(number) || number < 0 || ...
       number ~= fix(number)
        error("Input must be a non-negative integer.");
    end

    hexadecimal = dec2hex(number);
end

% ==================================================
% MAIN PROGRAM
% ==================================================

disp(" ");
disp("=== OBJECT CREATION ===");

circle = createCircle(5);
rectangle = createRectangle(4, 6);

% Polymorphism: common interface, different objects
shapes = {circle, rectangle};

for i = 1:length(shapes)
    disp(" ");
    disp(["Object ", num2str(i)]);
    displayShape(shapes{i});
end

% ==================================================
% BINARY AND HEXADECIMAL TESTING
% ==================================================

disp(" ");
disp("=== BINARY AND HEXADECIMAL ===");

values = [255, 42, 10, 16, 0];

for i = 1:length(values)
    value = values(i);

    disp(" ");
    disp(["Decimal: ", num2str(value)]);
    disp(["Binary: ", toBinary(value)]);
    disp(["Hexadecimal: ", toHexadecimal(value)]);
end

% ==================================================
% COMPLEXITY ANALYSIS
% ==================================================

disp(" ");
disp("=== COMPLEXITY ANALYSIS ===");

disp("Circle area: O(1)");
disp("Circle perimeter: O(1)");
disp("Rectangle area: O(1)");
disp("Rectangle perimeter: O(1)");
disp("Binary conversion: O(log n)");
disp("Hexadecimal conversion: O(log n)");
disp("Displaying n shapes: O(n)");

% ==================================================
% FINAL OUTPUT
% ==================================================
disp(" ");
disp("==========================================");
disp("       WMX OCTAVE MODULE COMPLETED");
disp("==========================================");
