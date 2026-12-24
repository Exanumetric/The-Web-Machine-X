//! ============================================================================
//! source: alphalib.zig (From The Web Machine X)
//! Serious, self-contained Zig utility & verification suite
//! Modules:
//!   1. System utilities and configuration
//!   2. Mathematical functions
//!   3. List and sequence processing
//!   4. String and text processing
//!   5. Diagnostics and logging
//!   6. Tests and demonstrations
//! ============================================================================

const std = @import("std");
const math = std.math;
const mem = std.mem;
const ascii = std.ascii;

// ============================================================================
// 1. SYSTEM UTILITIES AND CONFIGURATION
// ============================================================================

pub const Config = struct {
    profile_name: []const u8 = "bento-serious",
    chassis_style: []const u8 = "matte-black-rectangular",
    rest_cutoff_hour: u8 = 21,
    rest_cutoff_minute: u8 = 37,
    max_log_depth: usize = 64,
    strict_mode: bool = true,
    mount_root: []const u8 = "/mnt/webmachine",
    target_release: []const u8 = "2026-12-18",
};

pub const ConfigError = error{
    InvalidCutoffHour,
    InvalidCutoffMinute,
    EmptyMountRoot,
    ZeroLogDepth,
};

pub fn validateConfig(cfg: Config) ConfigError!void {
    if (cfg.rest_cutoff_hour > 23) return error.InvalidCutoffHour;
    if (cfg.rest_cutoff_minute > 59) return error.InvalidCutoffMinute;
    if (cfg.mount_root.len == 0) return error.EmptyMountRoot;
    if (cfg.max_log_depth == 0) return error.ZeroLogDepth;
}

pub fn hmToMinutes(hour: u32, minute: u32) u32 {
    return hour * 60 + minute;
}

pub fn pastDailyCutoff(current_minutes: u32, cutoff_hour: u8, cutoff_minute: u8) bool {
    const cutoff_mins = hmToMinutes(@as(u32, cutoff_hour), @as(u32, cutoff_minute));
    return current_minutes >= cutoff_mins;
}

pub fn formatMinutesHhmm(total_mins: u32, buf: *[5]u8) []const u8 {
    const wrapped = total_mins % 1440;
    const h: u8 = @intCast(wrapped / 60);
    const m: u8 = @intCast(wrapped % 60);

    buf[0] = @intCast('0' + (h / 10));
    buf[1] = @intCast('0' + (h % 10));
    buf[2] = ':';
    buf[3] = @intCast('0' + (m / 10));
    buf[4] = @intCast('0' + (m % 10));
    return buf[0..];
}

pub fn parseStrictU32(raw: []const u8, fallback: u32) u32 {
    const trimmed = trimAsciiWhitespace(raw);
    if (trimmed.len == 0) return fallback;
    return std.fmt.parseInt(u32, trimmed, 10) catch fallback;
}

pub fn parseStrictBool(raw: []const u8, fallback: bool) bool {
    const trimmed = trimAsciiWhitespace(raw);
    if (trimmed.len == 0) return fallback;
    if (ascii.eqlIgnoreCase(trimmed, "1") or
        ascii.eqlIgnoreCase(trimmed, "true") or
        ascii.eqlIgnoreCase(trimmed, "yes") or
        ascii.eqlIgnoreCase(trimmed, "on") or
        ascii.eqlIgnoreCase(trimmed, "strict"))
    {
        return true;
    }
    if (ascii.eqlIgnoreCase(trimmed, "0") or
        ascii.eqlIgnoreCase(trimmed, "false") or
        ascii.eqlIgnoreCase(trimmed, "no") or
        ascii.eqlIgnoreCase(trimmed, "off") or
        ascii.eqlIgnoreCase(trimmed, "relaxed"))
    {
        return false;
    }
    return fallback;
}

pub fn buildRuntimeConfig(allocator: mem.Allocator, base: Config) Config {
    // This Zig standard-library version does not expose environment access here.
    _ = allocator;
    return base;
}


pub fn elapsedSeconds(start_ns: i128, end_ns: i128) f64 {
    const delta = end_ns - start_ns;
    if (delta <= 0) return 0.0;
    return @as(f64, @floatFromInt(delta)) / 1_000_000_000.0;
}

// ============================================================================
// 2. MATHEMATICAL FUNCTIONS
// ============================================================================

pub fn clampF64(x: f64, lo: f64, hi: f64) f64 {
    if (x < lo) return lo;
    if (x > hi) return hi;
    return x;
}

pub fn clampI64(x: i64, lo: i64, hi: i64) i64 {
    if (x < lo) return lo;
    if (x > hi) return hi;
    return x;
}

pub fn lerpF64(a: f64, b: f64, t: f64) f64 {
    return a + t * (b - a);
}

pub fn smoothstepF64(edge0: f64, edge1: f64, x: f64) f64 {
    const span = edge1 - edge0;
    if (span == 0.0) return 0.0;
    const t = clampF64((x - edge0) / span, 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

pub fn gcdU64(a_in: u64, b_in: u64) u64 {
    var a = a_in;
    var b = b_in;
    while (b != 0) {
        const rem = a % b;
        a = b;
        b = rem;
    }
    return a;
}

pub fn lcmU64(a: u64, b: u64) u64 {
    if (a == 0 or b == 0) return 0;
    return (a / gcdU64(a, b)) * b;
}

pub fn modPowU64(base_in: u64, exp_in: u64, modulus: u64) u64 {
    if (modulus == 1) return 0;
    var result: u64 = 1;
    var base = base_in % modulus;
    var exp = exp_in;
    while (exp > 0) {
        if ((exp & 1) == 1) {
            result = @intCast((@as(u128, result) * @as(u128, base)) % @as(u128, modulus));
        }
        exp >>= 1;
        if (exp > 0) {
            base = @intCast((@as(u128, base) * @as(u128, base)) % @as(u128, modulus));
        }
    }
    return result;
}

pub fn isPrimeU64(n: u64) bool {
    if (n < 2) return false;
    if (n == 2) return true;
    if ((n % 2) == 0) return false;
    var d: u64 = 3;
    while (d * d <= n) : (d += 2) {
        if ((n % d) == 0) return false;
    }
    return true;
}

pub fn nthPrimeU64(n: usize) ?u64 {
    if (n == 0) return null;
    var candidate: u64 = 2;
    var count: usize = 0;
    while (true) : (candidate += 1) {
        if (isPrimeU64(candidate)) {
            count += 1;
            if (count == n) return candidate;
        }
    }
}

pub fn factorialU64(n: u64) ?u64 {
    var acc: u64 = 1;
    var i: u64 = 2;
    while (i <= n) : (i += 1) {
        const res = @mulWithOverflow(acc, i);
        if (res[1] != 0) return null;
        acc = res[0];
    }
    return acc;
}

pub fn binomialU64(n_in: u64, k_in: u64) u64 {
    if (k_in > n_in) return 0;
    if (k_in == 0 or k_in == n_in) return 1;
    const k = @min(k_in, n_in - k_in);
    var acc: u128 = 1;
    var i: u128 = 1;
    while (i <= k) : (i += 1) {
        acc = (acc * (@as(u128, n_in) - @as(u128, k) + i)) / i;
    }
    return @intCast(acc);
}

pub fn meanF64(values: []const f64) f64 {
    if (values.len == 0) return 0.0;
    var sum: f64 = 0.0;
    for (values) |v| {
        sum += v;
    }
    return sum / @as(f64, @floatFromInt(values.len));
}

pub fn varianceF64(values: []const f64, sample: bool) f64 {
    const n = values.len;
    if (n == 0) return 0.0;
    if (sample and n == 1) return 0.0;

    const mu = meanF64(values);
    var sq_sum: f64 = 0.0;
    for (values) |v| {
        const diff = v - mu;
        sq_sum += diff * diff;
    }

    const denom_count: usize = if (sample) n - 1 else n;
    return sq_sum / @as(f64, @floatFromInt(denom_count));
}

pub fn stddevF64(values: []const f64, sample: bool) f64 {
    return @sqrt(varianceF64(values, sample));
}

pub fn newtonSqrtF64(x: f64) f64 {
    if (x < 0.0) return math.nan(f64);
    if (x == 0.0) return 0.0;
    const eps: f64 = 1e-12;
    var guess: f64 = @max(1.0, 0.5 * x);
    var iter: usize = 0;
    while (iter < 128) : (iter += 1) {
        const next = 0.5 * (guess + x / guess);
        if (@abs(next - guess) <= eps * @max(1.0, @abs(next))) {
            return next;
        }
        guess = next;
    }
    return guess;
}

pub fn dotProductI64(a: []const i64, b: []const i64) i64 {
    const n = @min(a.len, b.len);
    var acc: i64 = 0;
    var i: usize = 0;
    while (i < n) : (i += 1) {
        acc += a[i] * b[i];
    }
    return acc;
}

// ============================================================================
// 3. LIST AND SEQUENCE PROCESSING
// ============================================================================

pub fn sumSliceI64(items: []const i64) i64 {
    var total: i64 = 0;
    for (items) |item| {
        total += item;
    }
    return total;
}

pub fn countMatchingI64(items: []const i64, comptime pred: fn (i64) bool) usize {
    var count: usize = 0;
    for (items) |item| {
        if (pred(item)) count += 1;
    }
    return count;
}

pub fn findFirstI64(items: []const i64, comptime pred: fn (i64) bool) ?i64 {
    for (items) |item| {
        if (pred(item)) return item;
    }
    return null;
}

pub fn takePrefixI64(items: []const i64, n: usize) []const i64 {
    const count = @min(items.len, n);
    return items[0..count];
}

pub fn dropPrefixI64(items: []const i64, n: usize) []const i64 {
    if (n >= items.len) return items[items.len..items.len];
    return items[n..];
}

pub fn keepMatchingAlloc(allocator: mem.Allocator, items: []const i64, comptime pred: fn (i64) bool) ![]i64 {
    var list: std.ArrayList(i64) = .empty;
    errdefer list.deinit(allocator);
    for (items) |item| {
        if (pred(item)) {
            try list.append(allocator, item);
        }
    }
    return list.toOwnedSlice(allocator);
}

pub fn fibonacciSequenceAlloc(allocator: mem.Allocator, count: usize) ![]u64 {
    var list: std.ArrayList(u64) = .empty;
    errdefer list.deinit(allocator);

    var a: u64 = 0;
    var b: u64 = 1;
    var i: usize = 0;
    while (i < count) : (i += 1) {
        try list.append(allocator, a);
        const next = a + b;
        a = b;
        b = next;
    }
    return list.toOwnedSlice(allocator);
}

pub fn rangeStepAlloc(allocator: mem.Allocator, start: i64, end: i64, step: i64) ![]i64 {
    var list: std.ArrayList(i64) = .empty;
    errdefer list.deinit(allocator);

    if (step == 0) return list.toOwnedSlice(allocator);
    if (step > 0 and start >= end) return list.toOwnedSlice(allocator);
    if (step < 0 and start <= end) return list.toOwnedSlice(allocator);

    var cur = start;
    if (step > 0) {
        while (cur < end) : (cur += step) {
            try list.append(allocator, cur);
        }
    } else {
        while (cur > end) : (cur += step) {
            try list.append(allocator, cur);
        }
    }
    return list.toOwnedSlice(allocator);
}

pub fn dedupSortedAlloc(allocator: mem.Allocator, sorted_items: []const i64) ![]i64 {
    var list: std.ArrayList(i64) = .empty;
    errdefer list.deinit(allocator);

    for (sorted_items, 0..) |item, idx| {
        if (idx == 0 or item != sorted_items[idx - 1]) {
            try list.append(allocator, item);
        }
    }
    return list.toOwnedSlice(allocator);
}

pub fn sortCopyAlloc(allocator: mem.Allocator, items: []const i64, descending: bool) ![]i64 {
    const copy = try allocator.alloc(i64, items.len);
    @memcpy(copy, items);
    if (!descending) {
        mem.sort(i64, copy, {}, comptime std.sort.asc(i64));
    } else {
        mem.sort(i64, copy, {}, comptime std.sort.desc(i64));
    }
    return copy;
}

// ============================================================================
// 4. STRING AND TEXT PROCESSING
// ============================================================================

pub fn isAsciiWhitespace(ch: u8) bool {
    return ch == ' ' or ch == '\t' or ch == '\n' or ch == '\r';
}

pub fn trimAsciiWhitespace(s: []const u8) []const u8 {
    var start: usize = 0;
    while (start < s.len and isAsciiWhitespace(s[start])) : (start += 1) {}

    var end: usize = s.len;
    while (end > start and isAsciiWhitespace(s[end - 1])) : (end -= 1) {}

    return s[start..end];
}

pub fn startsWith(haystack: []const u8, prefix: []const u8) bool {
    return mem.startsWith(u8, haystack, prefix);
}

pub fn endsWith(haystack: []const u8, suffix: []const u8) bool {
    return mem.endsWith(u8, haystack, suffix);
}

pub fn containsSubstring(haystack: []const u8, needle: []const u8) bool {
    return mem.indexOf(u8, haystack, needle) != null;
}

pub fn indexOfSubstring(haystack: []const u8, needle: []const u8, start_idx: usize) ?usize {
    if (start_idx > haystack.len) return null;
    const rel = mem.indexOf(u8, haystack[start_idx..], needle) orelse return null;
    return start_idx + rel;
}

pub fn replaceAllAlloc(allocator: mem.Allocator, text: []const u8, old_sub: []const u8, new_sub: []const u8) ![]u8 {
    if (old_sub.len == 0) {
        return allocator.dupe(u8, text);
    }
    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(allocator);

    var pos: usize = 0;
    while (indexOfSubstring(text, old_sub, pos)) |idx| {
        try out.appendSlice(allocator, text[pos..idx]);
        try out.appendSlice(allocator, new_sub);
        pos = idx + old_sub.len;
    }
    try out.appendSlice(allocator, text[pos..]);
    return out.toOwnedSlice(allocator);
}

pub fn joinWithAlloc(allocator: mem.Allocator, parts: []const []const u8, sep: []const u8) ![]u8 {
    var out: std.ArrayList(u8) = .empty;
    errdefer out.deinit(allocator);

    for (parts, 0..) |part, idx| {
        if (idx > 0) {
            try out.appendSlice(allocator, sep);
        }
        try out.appendSlice(allocator, part);
    }
    return out.toOwnedSlice(allocator);
}

pub fn padLeftAlloc(allocator: mem.Allocator, s: []const u8, target_len: usize, pad_char: u8) ![]u8 {
    if (s.len >= target_len) {
        return allocator.dupe(u8, s);
    }
    const pad_count = target_len - s.len;
    const out = try allocator.alloc(u8, target_len);
    @memset(out[0..pad_count], pad_char);
    @memcpy(out[pad_count..], s);
    return out;
}

pub fn wrapTextAlloc(allocator: mem.Allocator, text: []const u8, width: usize) ![][]u8 {
    var lines: std.ArrayList([]u8) = .empty;
    errdefer {
        for (lines.items) |line| allocator.free(line);
        lines.deinit(allocator);
    }

    if (width == 0) {
        try lines.append(allocator, try allocator.dupe(u8, text));
        return lines.toOwnedSlice(allocator);
    }

    var current: std.ArrayList(u8) = .empty;
    defer current.deinit(allocator);

    var iter = mem.tokenizeAny(u8, text, " \t\r\n");
    while (iter.next()) |word| {
        if (current.items.len == 0) {
            try current.appendSlice(allocator, word);
        } else if (current.items.len + 1 + word.len <= width) {
            try current.append(allocator, ' ');
            try current.appendSlice(allocator, word);
        } else {
            try lines.append(allocator, try current.toOwnedSlice(allocator));
            try current.appendSlice(allocator, word);
        }
    }

    if (current.items.len > 0) {
        try lines.append(allocator, try current.toOwnedSlice(allocator));
    }

    return lines.toOwnedSlice(allocator);
}

pub const KvPair = struct {
    key: []const u8,
    value: []const u8,
};

pub fn parseKvLinesAlloc(allocator: mem.Allocator, raw_text: []const u8) ![]KvPair {
    var pairs: std.ArrayList(KvPair) = .empty;
    errdefer pairs.deinit(allocator);

    var lines = mem.splitScalar(u8, raw_text, '\n');
    while (lines.next()) |raw_line| {
        const trimmed = trimAsciiWhitespace(raw_line);
        if (trimmed.len == 0 or startsWith(trimmed, "#")) continue;
        const eq_idx = mem.indexOfScalar(u8, trimmed, '=') orelse continue;
        const k = trimAsciiWhitespace(trimmed[0..eq_idx]);
        const v = trimAsciiWhitespace(trimmed[eq_idx + 1 ..]);
        if (k.len > 0) {
            try pairs.append(allocator, .{ .key = k, .value = v });
        }
    }
    return pairs.toOwnedSlice(allocator);
}

// ============================================================================
// 5. DIAGNOSTICS AND LOGGING
// ============================================================================

pub const LogLevel = enum(u8) {
    trace = 0,
    debug = 1,
    info = 2,
    warn = 3,
    err = 4,
    fatal = 5,
    pub fn label(self: LogLevel) []const u8 {
        return switch (self) {
            .trace => "TRACE",
            .debug => "DEBUG",
            .info => "INFO ",
            .warn => "WARN ",
            .err => "ERROR",
            .fatal => "FATAL",
        };
    }
};

pub const LogEntry = struct {
    timestamp_sec: f64,
    level: LogLevel,
    subsystem: []const u8,
    message: []const u8,
};

pub const DiagnosticBuffer = struct {
    entries: std.ArrayList(LogEntry),
    min_level: LogLevel,
    max_depth: usize,

    pub fn init(min_level: LogLevel, max_depth: usize) DiagnosticBuffer {
        return .{
            .entries = .empty,
            .min_level = min_level,
            .max_depth = if (max_depth == 0) 1 else max_depth,
        };
    }

    pub fn deinit(self: *DiagnosticBuffer, allocator: mem.Allocator) void {
        self.entries.deinit(allocator);
    }

    pub fn clear(self: *DiagnosticBuffer) void {
        self.entries.clearRetainingCapacity();
    }

    pub fn emit(
        self: *DiagnosticBuffer,
        allocator: mem.Allocator,
        level: LogLevel,
        subsystem: []const u8,
        message: []const u8,
    ) !void {
        
        if (@intFromEnum(level) < @intFromEnum(self.min_level)) return;

        while (self.entries.items.len >= self.max_depth) {
            _ = self.entries.orderedRemove(0);
        }

        try self.entries.append(allocator, .{
            .timestamp_sec = 0.0,
            .level = level,
            .subsystem = subsystem,
            .message = message,
        });
    }

    pub fn countLevel(self: *const DiagnosticBuffer, level: LogLevel) usize {
        var c: usize = 0;
        for (self.entries.items) |entry| {
            if (entry.level == level) c += 1;
        }
        return c;
    }

    pub fn isHealthy(self: *const DiagnosticBuffer, cfg: Config) bool {
        validateConfig(cfg) catch return false;
        return self.countLevel(.err) == 0 and self.countLevel(.fatal) == 0;
    }
};

pub fn assertInvariant(cond: bool, comptime msg: []const u8) !void {
    if (!cond) {
        std.debug.print("INVARIANT FAILED: {s}\n", .{msg});
        return error.InvariantViolation;
    }
}

fn printStdout(allocator: mem.Allocator, comptime format: []const u8, args: anytype) void {
    const text = std.fmt.allocPrint(allocator, format, args) catch return;
    defer allocator.free(text);
    _ = std.os.linux.write(1, text.ptr, text.len);
}

// ============================================================================
// 6. TESTS AND DEMONSTRATIONS
// ============================================================================

test "1. system utilities and configuration" {
    const base = Config{};
    try validateConfig(base);

    var bad = Config{};
    bad.rest_cutoff_hour = 24;
    try std.testing.expectError(error.InvalidCutoffHour, validateConfig(bad));

    try std.testing.expectEqual(@as(u32, 1297), hmToMinutes(21, 37));
    try std.testing.expect(pastDailyCutoff(1300, 21, 37));
    try std.testing.expect(!pastDailyCutoff(1200, 21, 37));

    var hhmm_buf: [5]u8 = undefined;
    try std.testing.expectEqualStrings("21:37", formatMinutesHhmm(1297, &hhmm_buf));

    try std.testing.expectEqual(@as(u32, 42), parseStrictU32("  42\n", 0));
    try std.testing.expectEqual(@as(u32, 99), parseStrictU32("nope", 99));
    try std.testing.expect(parseStrictBool("TRUE", false));
    try std.testing.expect(!parseStrictBool("0", true));
}

test "2. mathematical functions" {
    try std.testing.expectEqual(@as(i64, 0), clampI64(-10, 0, 10));
    try std.testing.expectEqual(@as(i64, 10), clampI64(25, 0, 10));
    try std.testing.expectApproxEqAbs(@as(f64, 12.5), lerpF64(10.0, 20.0, 0.25), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 0.5), smoothstepF64(0.0, 10.0, 5.0), 1e-9);

    try std.testing.expectEqual(@as(u64, 6), gcdU64(48, 18));
    try std.testing.expectEqual(@as(u64, 36), lcmU64(12, 18));
    try std.testing.expectEqual(@as(u64, 3), modPowU64(3, 13, 7));

    try std.testing.expect(isPrimeU64(2));
    try std.testing.expect(isPrimeU64(29));
    try std.testing.expect(!isPrimeU64(21));
    try std.testing.expectEqual(@as(?u64, 11), nthPrimeU64(5));

    try std.testing.expectEqual(@as(?u64, 120), factorialU64(5));
    try std.testing.expectEqual(@as(u64, 10), binomialU64(5, 2));

    const vals = [_]f64{ 2.0, 4.0, 6.0 };
    try std.testing.expectApproxEqAbs(@as(f64, 4.0), meanF64(&vals), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 9.0), newtonSqrtF64(81.0), 1e-9);

    const a = [_]i64{ 1, 2, 3 };
    const b = [_]i64{ 4, 5, 6 };
    try std.testing.expectEqual(@as(i64, 32), dotProductI64(&a, &b));
}

test "3. list and sequence processing" {
    const allocator = std.testing.allocator;
    const nums = [_]i64{ 5, 2, 9, 1, 5, 6 };

    try std.testing.expectEqual(@as(i64, 28), sumSliceI64(&nums));
    try std.testing.expectEqual(@as(i64, 5), takePrefixI64(&nums, 1)[0]);
    try std.testing.expectEqual(@as(usize, 4), dropPrefixI64(&nums, 2).len);

    const fibs = try fibonacciSequenceAlloc(allocator, 6);
    defer allocator.free(fibs);
    try std.testing.expectEqualSlices(u64, &[_]u64{ 0, 1, 1, 2, 3, 5 }, fibs);

    const sorted = try sortCopyAlloc(allocator, &nums, false);
    defer allocator.free(sorted);
    try std.testing.expectEqualSlices(i64, &[_]i64{ 1, 2, 5, 5, 6, 9 }, sorted);

    const deduped = try dedupSortedAlloc(allocator, sorted);
    defer allocator.free(deduped);
    try std.testing.expectEqualSlices(i64, &[_]i64{ 1, 2, 5, 6, 9 }, deduped);

    const stepped = try rangeStepAlloc(allocator, 0, 10, 3);
    defer allocator.free(stepped);
    try std.testing.expectEqualSlices(i64, &[_]i64{ 0, 3, 6, 9 }, stepped);
}

test "4. string and text processing" {
    const allocator = std.testing.allocator;

    try std.testing.expectEqualStrings("hello world", trimAsciiWhitespace("  \t hello world \n "));
    try std.testing.expect(startsWith("thinkpad-john", "thinkpad"));
    try std.testing.expect(endsWith("mountnum.rs", ".rs"));
    try std.testing.expect(containsSubstring("bento-serious-bento", "serious"));

    const replaced = try replaceAllAlloc(allocator, "a-b-a-b", "a", "X");
    defer allocator.free(replaced);
    try std.testing.expectEqualStrings("X-b-X-b", replaced);

    const joined = try joinWithAlloc(allocator, &[_][]const u8{ "a", "b", "c" }, "-");
    defer allocator.free(joined);
    try std.testing.expectEqualStrings("a-b-c", joined);

    const padded = try padLeftAlloc(allocator, "7", 3, '0');
    defer allocator.free(padded);
    try std.testing.expectEqualStrings("007", padded);

    const pairs = try parseKvLinesAlloc(allocator, "# comment\nmode = strict\n\nrole = caretaker\n");
    defer allocator.free(pairs);
    try std.testing.expectEqual(@as(usize, 2), pairs.len);
    try std.testing.expectEqualStrings("mode", pairs[0].key);
    try std.testing.expectEqualStrings("caretaker", pairs[1].value);
}

test "5. diagnostics and logging" {
    const allocator = std.testing.allocator;
    var diag = DiagnosticBuffer.init(.info, 16);
    defer diag.deinit(allocator);

    try diag.emit(allocator, .debug, "diag", "filtered debug message");
    try diag.emit(allocator, .info, "diag", "visible info message");
    try diag.emit(allocator, .warn, "diag", "visible warn message");

    try std.testing.expectEqual(@as(usize, 2), diag.entries.items.len);
    try std.testing.expectEqual(@as(usize, 1), diag.countLevel(.warn));
    try std.testing.expect(diag.isHealthy(Config{}));

    try diag.emit(allocator, .err, "diag", "error entry");
    try std.testing.expect(!diag.isHealthy(Config{}));

    diag.clear();
    try std.testing.expectEqual(@as(usize, 0), diag.entries.items.len);
}

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    const cfg = buildRuntimeConfig(allocator, Config{});
    try validateConfig(cfg);
    var diag = DiagnosticBuffer.init(.info, cfg.max_log_depth);
    defer diag.deinit(allocator);
    const fibs = try fibonacciSequenceAlloc(allocator, 10);
    defer allocator.free(fibs);

    var hhmm_buf: [5]u8 = undefined;
    const cutoff_str = formatMinutesHhmm(
        hmToMinutes(@as(u32, cfg.rest_cutoff_hour), @as(u32, cfg.rest_cutoff_minute)),
        &hhmm_buf,
    );

    try diag.emit(allocator, .info, "demo", "Web Machine X Zig core initialized");
    printStdout(allocator, "============================================================\n", .{});
    printStdout(allocator, "The Web Machine X v0.4 - ZIG CORE DEMONSTRATION\n", .{});
    printStdout(allocator, "============================================================\n", .{});
    printStdout(allocator, "Profile: {s} | Chassis: {s}\n", .{ cfg.profile_name, cfg.chassis_style });
    printStdout(allocator, "Mount Root: {s} | Target Release: {s}\n", .{ cfg.mount_root, cfg.target_release });
    printStdout(allocator, "Daily Cutoff: {s} | Healthy: {}\n", .{ cutoff_str, diag.isHealthy(cfg) });
    printStdout(allocator, "GCD(84, 126): {d} | 5th Prime: {?d}\n", .{ gcdU64(84, 126), nthPrimeU64(5) });
    printStdout(allocator, "Fibonacci(10) generated (last={d})\n", .{fibs[fibs.len - 1]});
}
