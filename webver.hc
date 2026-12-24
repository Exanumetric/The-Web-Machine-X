/* ===== WMX HOLYC SHOWCASE ===== */
/*
 * The Web Machine X - HolyC Showcase
 * A broad educational source collection for HolyC.
 * HolyC is the native language of TempleOS.
 * Some examples use TempleOS-specific APIs.
 */

#define WMX_VERSION 4
#define WMX_MAX_ITEMS 32

#define WMX_STATE_IDLE    0
#define WMX_STATE_RUNNING 1
#define WMX_STATE_PAUSED  2
#define WMX_STATE_DONE    3

U0 WmxBanner()
{
    "The Web Machine X v0.4 - HolyC Showcase\n";
    "HolyC language examples\n";
}


/* ===== BASIC TYPES AND VARIABLES ===== */
U0 BasicTypesDemo()
{
    I8 signed_byte = -8;
    U8 unsigned_byte = 8;
    I16 signed_short = -160;
    U16 unsigned_short = 160;
    I32 signed_int = -32000;
    U32 unsigned_int = 32000;
    I64 signed_long = -64000;
    U64 unsigned_long = 64000;
    F64 decimal_value = 3.141592653589793;
    Bool is_ready = TRUE;
    U8 letter = 'A';
    "Basic type values are initialized.\n";
}

U0 ConstantsDemo()
{
    I64 seconds_per_minute = 60;
    I64 minutes_per_hour = 60;
    I64 seconds_per_hour = seconds_per_minute * minutes_per_hour;
    "Seconds per hour: %d\n", seconds_per_hour;
}


/* ===== EXPRESSIONS AND OPERATORS ===== */
U0 ArithmeticDemo()
{
    I64 a = 21;
    I64 b = 6;
    I64 sum = a + b;
    I64 difference = a - b;
    I64 product = a * b;
    I64 quotient = a / b;
    I64 remainder = a % b;
    "sum=%d difference=%d product=%d\n", sum, difference, product;
    "quotient=%d remainder=%d\n", quotient, remainder;
}

U0 ComparisonDemo()
{
    I32 left = 12;
    I32 right = 18;
    if (left < right)
        "left is smaller\n";
    if (left != right)
        "values are different\n";
}

U0 BooleanDemo()
{
    Bool online = TRUE;
    Bool available = FALSE;
    if (online && !available)
        "online, but unavailable\n";
    if (online || available)
        "at least one condition is true\n";
}


/* ===== CONDITIONALS AND LOOPS ===== */
U0 IfElseDemo(I32 value)
{
    if (value > 0)
        "positive\n";
    else if (value < 0)
        "negative\n";
    else
        "zero\n";
}

U0 SwitchDemo(I32 choice)
{
    switch (choice)
    {
        case 1:
            "one\n";
            break;
        case 2:
            "two\n";
            break;
        case 3:
            "three\n";
            break;
        default:
            "other\n";
    }
}

U0 ForLoopDemo()
{
    I32 i;
    for (i = 0; i < 5; i++)
        "iteration %d\n", i;
}

U0 WhileLoopDemo()
{
    I32 count = 3;
    while (count > 0)
    {
        "count=%d\n", count;
        count--;
    }
}

U0 DoWhileDemo()
{
    I32 count = 0;
    do
    {
        "runs at least once: %d\n", count;
        count++;
    } while (count < 1);
}


/* ===== FUNCTIONS ===== */
I64 AddValues(I64 a, I64 b)
{
    return a + b;
}

I64 MultiplyValues(I64 a, I64 b)
{
    return a * b;
}

I64 SquareValue(I64 value)
{
    return value * value;
}

I64 CubeValue(I64 value)
{
    return value * value * value;
}

Bool IsEven(I64 value)
{
    return (value % 2) == 0;
}

Bool IsOdd(I64 value)
{
    return (value % 2) != 0;
}

I64 Minimum(I64 a, I64 b)
{
    if (a < b)
        return a;
    return b;
}

I64 Maximum(I64 a, I64 b)
{
    if (a > b)
        return a;
    return b;
}

I64 Factorial(I64 n)
{
    I64 result = 1;
    I64 i;
    if (n < 0)
        return 0;
    for (i = 2; i <= n; i++)
        result *= i;
    return result;
}

I64 Fibonacci(I64 n)
{
    I64 a = 0;
    I64 b = 1;
    I64 next;
    I64 i;
    if (n <= 0)
        return 0;
    for (i = 1; i < n; i++)
    {
        next = a + b;
        a = b;
        b = next;
    }
    return b;
}


/* ===== ARRAYS ===== */
U0 ArrayDemo()
{
    I64 values[5] = { 4, 8, 15, 16, 23 };
    I64 i;
    for (i = 0; i < 5; i++)
        "values[%d]=%d\n", i, values[i];
}

I64 SumArray(I64 *values, I64 count)
{
    I64 sum = 0;
    I64 i;
    for (i = 0; i < count; i++)
        sum += values[i];
    return sum;
}

I64 FindMaximum(I64 *values, I64 count)
{
    I64 maximum;
    I64 i;
    if (count <= 0)
        return 0;
    maximum = values[0];
    for (i = 1; i < count; i++)
        if (values[i] > maximum)
            maximum = values[i];
    return maximum;
}

U0 ReverseArray(I64 *values, I64 count)
{
    I64 left = 0;
    I64 right = count - 1;
    I64 temporary;
    while (left < right)
    {
        temporary = values[left];
        values[left] = values[right];
        values[right] = temporary;
        left++;
        right--;
    }
}

U0 BubbleSort(I64 *values, I64 count)
{
    I64 i;
    I64 j;
    I64 temporary;
    for (i = 0; i < count; i++)
        for (j = 0; j + 1 < count - i; j++)
            if (values[j] > values[j + 1])
            {
                temporary = values[j];
                values[j] = values[j + 1];
                values[j + 1] = temporary;
            }
}


/* ===== CLASSES AND CONSTANTS ===== */
class WmxPoint
{
    I64 x;
    I64 y;
};

class WmxRecord
{
    U32 id;
    U32 flags;
    I64 value;
};

U0 PointDemo()
{
    WmxPoint point;
    point.x = 10;
    point.y = 20;
    "point=(%d,%d)\n", point.x, point.y;
}

U0 RecordDemo()
{
    WmxRecord record;
    record.id = 1;
    record.flags = 0;
    record.value = 256;
    "record id=%d value=%d\n", record.id, record.value;
}


/* ===== POINTERS ===== */
U0 PointerDemo()
{
    I64 value = 42;
    I64 *pointer = &value;
    "value=%d\n", value;
    "through pointer=%d\n", *pointer;
    *pointer = 84;
    "updated value=%d\n", value;
}

U0 PointerWalk(I64 *values, I64 count)
{
    I64 i;
    for (i = 0; i < count; i++)
        "item=%d\n", *(values + i);
}


/* ===== STRINGS ===== */
U0 StringLiteralDemo()
{
    U8 *message = "Hello from HolyC";
    "%s\n", message;
}

U0 StringLengthDemo()
{
    U8 *text = "TempleOS";
    I64 length = StrLen(text);
    "length=%d\n", length;
}

U0 StringCompareDemo()
{
    U8 *first = "WMX";
    U8 *second = "WMX";
    if (!StrCmp(first, second))
        "strings match\n";
}


/* ===== MEMORY AND RUNTIME NOTES ===== */
/*
 * HolyC runs in the TempleOS environment.
 * Memory and runtime conventions differ from hosted C.
 * Use the target environment's documentation when
 * working with allocation, files, devices, or graphics.
 */

U0 MemoryConceptsDemo()
{
    I64 local_value = 100;
    I64 *local_pointer = &local_value;
    "local value=%d\n", *local_pointer;
}

U0 RuntimeInfoDemo()
{
    "This example is intended for TempleOS HolyC.\n";
    "Check the target version for available APIs.\n";
}


/* ===== TEMPLEOS-STYLE DISPLAY EXAMPLES ===== */
U0 PrintLinesDemo()
{
    "------------------------------\n";
    "The Web Machine X\n";
    "HolyC module\n";
    "------------------------------\n";
}

U0 ColorConceptDemo()
{
    /* Color and graphics APIs are environment-specific. */
    "Use TempleOS graphics documentation for drawing.\n";
}

U0 UserInputConceptDemo()
{
    /* Input APIs vary with the TempleOS runtime. */
    "Input handling belongs to the target environment.\n";
}


/* ===== TESTS AND SMALL ALGORITHMS ===== */
U0 BasicTests()
{
    if (AddValues(2, 3) != 5)
        "AddValues test failed\n";
    else
        "AddValues test passed\n";
    if (SquareValue(9) != 81)
        "SquareValue test failed\n";
    else
        "SquareValue test passed\n";
    if (Factorial(5) != 120)
        "Factorial test failed\n";
    else
        "Factorial test passed\n";
    if (Fibonacci(10) != 55)
        "Fibonacci test failed\n";
    else
        "Fibonacci test passed\n";
}

Bool IsPrime(I64 n)
{
    I64 divisor;
    if (n < 2)
        return FALSE;
    for (divisor = 2; divisor * divisor <= n; divisor++)
        if (n % divisor == 0)
            return FALSE;
    return TRUE;
}

I64 GreatestCommonDivisor(I64 a, I64 b)
{
    I64 temporary;
    while (b != 0)
    {
        temporary = b;
        b = a % b;
        a = temporary;
    }
    return a;
}

I64 PowerInteger(I64 base, I64 exponent)
{
    I64 result = 1;
    I64 i;
    if (exponent < 0)
        return 0;
    for (i = 0; i < exponent; i++)
        result *= base;
    return result;
}


/* ===== WMX ENTRY POINT ===== */
U0 WmxHolyCShowcase()
{
    WmxBanner();
    BasicTypesDemo();
    ConstantsDemo();
    ArithmeticDemo();
    ComparisonDemo();
    BooleanDemo();
    IfElseDemo(7);
    SwitchDemo(2);
    ForLoopDemo();
    WhileLoopDemo();
    DoWhileDemo();
    ArrayDemo();
    PointDemo();
    RecordDemo();
    PointerDemo();
    StringLiteralDemo();
    StringLengthDemo();
    StringCompareDemo();
    MemoryConceptsDemo();
    RuntimeInfoDemo();
    PrintLinesDemo();
    ColorConceptDemo();
    UserInputConceptDemo();
    BasicTests();
    "HolyC showcase finished.\n";
}

/* Run WmxHolyCShowcase() from the TempleOS prompt. */
/* WMX HolyC reference note: review this example in TempleOS. */
/* End of The Web Machine X HolyC showcase. */

I64 main()
{
    WmxHolyCShowcase();
    return 0;
}
