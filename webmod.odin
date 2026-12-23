package main

import "core:fmt"

/* ===== WMX ODIN SHOWCASE ===== */
/*
 * The Web Machine X - Odin Showcase
 * A clean, self-contained educational collection for Odin.
 */

WMX_VERSION   :: "0.3"
WMX_MAX_ITEMS :: 32

WmxState :: enum {
	Idle,
	Running,
	Paused,
	Done,
}

WmxPoint :: struct {
	x: i64,
	y: i64,
}

WmxRecord :: struct {
	id:    u32,
	flags: u32,
	value: i64,
}

wmx_banner :: proc() {
	fmt.printf("The Web Machine X v%s - Odin Showcase\n", WMX_VERSION)
	fmt.println("Odin language examples")
}


/* ===== BASIC TYPES AND VARIABLES ===== */
basic_types_demo :: proc() {
	signed_byte:   i8   = -8
	unsigned_byte: u8   = 8
	signed_short:  i16  = -160
	unsigned_short: u16 = 160
	signed_int:    i32  = -32000
	unsigned_int:  u32  = 32000
	signed_long:   i64  = -64000
	unsigned_long: u64  = 64000
	decimal_value: f64  = 3.141592653589793
	is_ready:      bool = true
	letter:        rune = 'A'
	_ = signed_byte
	_ = unsigned_byte
	_ = signed_short
	_ = unsigned_short
	_ = signed_int
	_ = unsigned_int
	_ = signed_long
	_ = unsigned_long
	_ = decimal_value
	_ = is_ready
	_ = letter
	fmt.println("Basic type values are initialized.")
}

constants_demo :: proc() {
	seconds_per_minute: i64 = 60
	minutes_per_hour:   i64 = 60
	seconds_per_hour := seconds_per_minute * minutes_per_hour
	fmt.printf("Seconds per hour: %d\n", seconds_per_hour)
}


/* ===== EXPRESSIONS AND OPERATORS ===== */
arithmetic_demo :: proc() {
	a: i64 = 21
	b: i64 = 6
	sum        := a + b
	difference := a - b
	product    := a * b
	quotient   := a / b
	remainder  := a % b
	fmt.printf("sum=%d difference=%d product=%d\n", sum, difference, product)
	fmt.printf("quotient=%d remainder=%d\n", quotient, remainder)
}

comparison_demo :: proc() {
	left:  i32 = 12
	right: i32 = 18
	if left < right {
		fmt.println("left is smaller")
	}
	if left != right {
		fmt.println("values are different")
	}
}

boolean_demo :: proc() {
	online    := true
	available := false
	if online && !available {
		fmt.println("online, but unavailable")
	}
	if online || available {
		fmt.println("at least one condition is true")
	}
}


/* ===== CONDITIONALS AND LOOPS ===== */
if_else_demo :: proc(value: i32) {
	if value > 0 {
		fmt.println("positive")
	} else if value < 0 {
		fmt.println("negative")
	} else {
		fmt.println("zero")
	}
}

switch_demo :: proc(choice: i32) {
	switch choice {
	case 1:
		fmt.println("one")
	case 2:
		fmt.println("two")
	case 3:
		fmt.println("three")
	case:
		fmt.println("other")
	}
}

for_loop_demo :: proc() {
	for i := 0; i < 5; i += 1 {
		fmt.printf("iteration %d\n", i)
	}
}

while_loop_demo :: proc() {
	count: i32 = 3
	for count > 0 {
		fmt.printf("count=%d\n", count)
		count -= 1
	}
}

do_while_demo :: proc() {
	count: i32 = 0
	for {
		fmt.printf("runs at least once: %d\n", count)
		count += 1
		if count >= 1 {
			break
		}
	}
}


/* ===== FUNCTIONS ===== */
add_values      :: proc(a, b: i64) -> i64 { return a + b }
multiply_values :: proc(a, b: i64) -> i64 { return a * b }
square_value    :: proc(v: i64)    -> i64 { return v * v }
cube_value      :: proc(v: i64)    -> i64 { return v * v * v }
is_even         :: proc(v: i64)    -> bool { return v % 2 == 0 }
is_odd          :: proc(v: i64)    -> bool { return v % 2 != 0 }

minimum :: proc(a, b: i64) -> i64 {
	return a if a < b else b
}

maximum :: proc(a, b: i64) -> i64 {
	return a if a > b else b
}

factorial :: proc(n: i64) -> i64 {
	if n < 0 {
		return 0
	}
	result: i64 = 1
	for i: i64 = 2; i <= n; i += 1 {
		result *= i
	}
	return result
}

fibonacci :: proc(n: i64) -> i64 {
	if n <= 0 {
		return 0
	}
	a: i64 = 0
	b: i64 = 1
	for i: i64 = 1; i < n; i += 1 {
		next := a + b
		a = b
		b = next
	}
	return b
}


/* ===== ARRAYS AND SLICES ===== */
array_demo :: proc() {
	values := [5]i64{4, 8, 15, 16, 23}
	for v, i in values {
		fmt.printf("values[%d]=%d\n", i, v)
	}
}

sum_array :: proc(values: []i64) -> i64 {
	sum: i64 = 0
	for v in values {
		sum += v
	}
	return sum
}

find_maximum :: proc(values: []i64) -> i64 {
	if len(values) <= 0 {
		return 0
	}
	max_val := values[0]
	for v in values[1:] {
		if v > max_val {
			max_val = v
		}
	}
	return max_val
}

reverse_array :: proc(values: []i64) {
	left  := 0
	right := len(values) - 1
	for left < right {
		values[left], values[right] = values[right], values[left]
		left  += 1
		right -= 1
	}
}

bubble_sort :: proc(values: []i64) {
	n := len(values)
	for i := 0; i < n; i += 1 {
		for j := 0; j + 1 < n - i; j += 1 {
			if values[j] > values[j + 1] {
				values[j], values[j + 1] = values[j + 1], values[j]
			}
		}
	}
}


/* ===== STRUCTS AND ENUMS ===== */
point_demo :: proc() {
	point := WmxPoint{x = 10, y = 20}
	fmt.printf("point=(%d,%d)\n", point.x, point.y)
}

record_demo :: proc() {
	record := WmxRecord{id = 1, flags = 0, value = 256}
	fmt.printf("record id=%d value=%d\n", record.id, record.value)
}

state_demo :: proc() {
	state := WmxState.Running
	fmt.printf("state=%v\n", state)
}


/* ===== POINTERS ===== */
pointer_demo :: proc() {
	value: i64 = 42
	ptr := &value
	fmt.printf("value=%d\n", value)
	fmt.printf("through pointer=%d\n", ptr^)
	ptr^ = 84
	fmt.printf("updated value=%d\n", value)
}


/* ===== STRINGS ===== */
string_demo :: proc() {
	message := "Hello from Odin"
	fmt.println(message)

	text := "Odin"
	fmt.printf("length=%d\n", len(text))

	first  := "WMX"
	second := "WMX"
	if first == second {
		fmt.println("strings match")
	}
}


/* ===== TESTS AND SMALL ALGORITHMS ===== */
basic_tests :: proc() {
	if add_values(2, 3) != 5 {
		fmt.println("add_values test failed")
	} else {
		fmt.println("add_values test passed")
	}
	if square_value(9) != 81 {
		fmt.println("square_value test failed")
	} else {
		fmt.println("square_value test passed")
	}
	if factorial(5) != 120 {
		fmt.println("factorial test failed")
	} else {
		fmt.println("factorial test passed")
	}
	if fibonacci(10) != 55 {
		fmt.println("fibonacci test failed")
	} else {
		fmt.println("fibonacci test passed")
	}
}

is_prime :: proc(n: i64) -> bool {
	if n < 2 {
		return false
	}
	for d: i64 = 2; d * d <= n; d += 1 {
		if n % d == 0 {
			return false
		}
	}
	return true
}

gcd :: proc(a, b: i64) -> i64 {
	x, y := a, b
	for y != 0 {
		x, y = y, x % y
	}
	return x
}

power_int :: proc(base, exponent: i64) -> i64 {
	if exponent < 0 {
		return 0
	}
	result: i64 = 1
	for i: i64 = 0; i < exponent; i += 1 {
		result *= base
	}
	return result
}

/* ===== WMX ENTRY POINT ===== */
main :: proc() {
	wmx_banner()
	basic_types_demo()
	constants_demo()
	arithmetic_demo()
	comparison_demo()
	boolean_demo()
	if_else_demo(7)
	switch_demo(2)
	for_loop_demo()
	while_loop_demo()
	do_while_demo()
	array_demo()
	point_demo()
	record_demo()
	state_demo()
	pointer_demo()
	string_demo()
	basic_tests()
	fmt.println("Odin showcase finished.")
}
