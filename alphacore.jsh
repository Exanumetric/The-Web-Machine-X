/**
 * The Web Machine X - JShell Core
 * Interactive Java utilities and demonstrations.
 */

String welcome() {
    return "Welcome to The Web Machine X v0.3";
}

long square(long value) {
    return value * value;
}

boolean isEven(int value) {
    return value % 2 == 0;
}

int clamp(int value, int minimum, int maximum) {
    if (minimum > maximum) {
        throw new IllegalArgumentException(
            "Invalid range"
        );
    }

    return Math.max(minimum, Math.min(value, maximum));
}

String reverseText(String value) {
    return new StringBuilder(value).reverse().toString();
}

String repeatText(String value, int count) {
    return value.repeat(count);
}

// Demonstrations
System.out.println(welcome());
System.out.println(square(1000));
System.out.println(isEven(42));
System.out.println(clamp(150, 0, 100));
System.out.println(reverseText("EXANUMETRIC"));
System.out.println(repeatText("WMX ", 3));
