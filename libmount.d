// ============================================================
// THE WEB MACHINE X
// D SYSTEM MODULE
// Developer: Exanumetric
// ============================================================

import std.stdio;
import std.string;
import std.format;
import std.conv;
import std.algorithm.searching : canFind;

// ------------------------------------------------------------
// 1. ABSTRACT CLASS AND INHERITANCE
// ------------------------------------------------------------

abstract class WMXComponent
{
    protected string componentName;

    this(string name)
    {
        componentName = name;
    }

    abstract void execute();

    string getName()
    {
        return componentName;
    }
}

class WMXCore : WMXComponent
{
    this()
    {
        super("WMX Core");
    }
    override void execute()
    {
        writeln("Core subsystem initialized.");
    }
}

class WMXMemory : WMXComponent
{
    this()
    {
        super("WMX Memory");
    }

    override void execute()
    {
        writeln("Memory subsystem initialized.");
    }
}

class WMXNetwork : WMXComponent
{
    this()
    {
        super("WMX Network");
    }

    override void execute()
    {
        writeln("Network subsystem initialized.");
    }
}

// ------------------------------------------------------------
// 2. ENCAPSULATION
// ------------------------------------------------------------

class WMXRegistry
{
    private string[] languages;

    this()
    {
        languages = [];
    }

    void addLanguage(string language)
    {
        if (languages.canFind(language))
            return;

        languages ~= language;
    }

    size_t count()
    {
        return languages.length;
    }

    void display()
    {
        writeln("\nLANGUAGE REGISTRY");

        foreach (index, language; languages)
        {
            writefln("%s. %s", index + 1, language);
        }
    }
}

// ------------------------------------------------------------
// 3. BINARY REPRESENTATION
// ------------------------------------------------------------

string toBinary(uint number)
{
    if (number == 0)
        return "0";

    string result;

    while (number > 0)
    {
        result = (number & 1 ? "1" : "0") ~ result;
        number >>= 1;
    }

    return result;
}

// ------------------------------------------------------------
// 4. HEXADECIMAL REPRESENTATION
// ------------------------------------------------------------

string toHex(uint number)
{
    return format("%X", number);
}

// ------------------------------------------------------------
// 5. POINTER DEMONSTRATION
// ------------------------------------------------------------

void pointerDemo()
{
    writeln("\nPOINTER DEMONSTRATION");

    int value = 100;

    int* pointer = &value;

    writeln("Original value: ", value);
    writeln("Dereferenced pointer: ", *pointer);

    *pointer = 200;

    writeln("Updated value: ", value);
}

// ------------------------------------------------------------
// 6. GENERIC TEMPLATE
// ------------------------------------------------------------

T maximum(T)(T first, T second)
{
    return first > second ? first : second;
}

// ------------------------------------------------------------
// 7. LINEAR SEARCH O(n)
// ------------------------------------------------------------

int linearSearch(int[] values, int target)
{
    foreach (index, value; values)
    {
        if (value == target)
            return cast(int) index;
    }

    return -1;
}

// ------------------------------------------------------------
// 8. BINARY SEARCH O(log n)
// ------------------------------------------------------------

int binarySearch(int[] values, int target)
{
    int low = 0;
    int high = cast(int) values.length - 1;

    while (low <= high)
    {
        int middle = low + (high - low) / 2;

        if (values[middle] == target)
            return middle;

        if (values[middle] < target)
            low = middle + 1;
        else
            high = middle - 1;
    }

    return -1;
}

// ------------------------------------------------------------
// 9. MAIN PROGRAM
// ------------------------------------------------------------

void main()
{
    writeln("================================");
    writeln("  The Web Machine X v0.4");
    writeln("       D SYSTEM MODULE");
    writeln("================================");

    // Polymorphism
    writeln("\n[1] POLYMORPHISM");

    WMXComponent[] components =
    [
        new WMXCore(),
        new WMXMemory(),
        new WMXNetwork()
    ];

    foreach (component; components)
    {
        write(component.getName(), ": ");
        component.execute();
    }

    // Encapsulation
    writeln("\n[2] ENCAPSULATION");

    auto registry = new WMXRegistry();

    registry.addLanguage("D");
    registry.addLanguage("Crystal");
    registry.addLanguage("OCaml");
    registry.addLanguage("BASIC");

    registry.display();

    writeln("Total: ", registry.count());

    // Binary
    writeln("\n[3] BINARY");

    uint number = 42;

    writeln("Decimal: ", number);
    writeln("Binary: ", toBinary(number));

    // Hexadecimal
    writeln("\n[4] HEXADECIMAL");

    writeln("Hexadecimal: 0x", toHex(number));

    // Pointer
    writeln("\n[5] POINTER");

    pointerDemo();

    // Templates
    writeln("\n[6] GENERIC TEMPLATE");

    writeln("Maximum: ", maximum(100, 250));

    // Complexity
    writeln("\n[7] ALGORITHM COMPLEXITY");

    int[] values = [10, 20, 30, 40, 50, 60, 70, 80];

    writeln("Linear search: ",
        linearSearch(values, 60));

    writeln("Binary search: ",
        binarySearch(values, 60));

    writeln("Linear search: O(n)");
    writeln("Binary search: O(log n)");

    writeln("\n================================");
    writeln("WMX D MODULE COMPLETED");
    writeln("================================");
}
