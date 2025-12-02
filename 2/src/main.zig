const std = @import("std");
const Data = @import("data");
const utils = @import("utils");

const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;
const GPA = std.heap.GeneralPurposeAllocator;
const ns2sec = utils.ns2sec;

const log = std.log.scoped(.AoC);
const print = std.debug.print;

pub fn main() !void {
    var gpa = GPA(.{}){};
    defer _ = gpa.deinit(); // Performs leak checking
    const alloc = gpa.allocator();

    var T = try std.time.Timer.start();

    const res1 = try part1(Data.input, alloc);
    log.info("Part 1 answer: << {d} >>", .{res1});
    log.info("Part 1 took {d:.6}s", .{ns2sec(T.lap())});

    const res2 = try part2(Data.input, alloc);
    log.info("Part 2 answer: << {d} >>", .{res2});
    log.info("Part 2 took {d:.6}s", .{ns2sec(T.lap())});
}

// ------------ Tests ------------

test "part1 test input" {
    log.warn(" -- Running Tests --", .{});

    const answer: usize = 1227775554;

    const alloc = std.testing.allocator;
    const res = try part1(Data.test_input, alloc);
    log.warn("[Test] Part 1: {d}", .{res});
    try std.testing.expectEqual(answer, res);
}

test "part2 test input" {
    const answer: usize = 4174379265;

    const alloc = std.testing.allocator;
    const res = try part2(Data.test_input, alloc);
    log.warn("[Test] Part 2: {d}", .{res});
    try std.testing.expectEqual(answer, res);
}

// ------------ Part 1 Solution ------------

pub fn part1(input: []const u8, _: Allocator) !usize {
    var iter = std.mem.splitScalar(u8, input, ',');
    var buf: [32]u8 = undefined;
    var count: usize = 0;
    while (iter.next()) |section| {
        var parts = std.mem.splitAny(u8, section, "-\n");
        const num1_s = parts.next().?;
        const num2_s = parts.next().?;

        // std.debug.print("Num1: {s}, num2: {s}\n", .{ num1_s, num2_s });

        if (num1_s.len == 0 or num2_s.len == 0) break;

        const num1: usize = try std.fmt.parseInt(usize, num1_s, 10);
        const num2: usize = try std.fmt.parseInt(usize, num2_s, 10);

        for (num1..num2 + 1) |num| {
            const num_s = try std.fmt.bufPrint(&buf, "{d}", .{num});
            if (isInvalid(num_s)) {
                count += num;
                // std.debug.print("Found invalid number: {d}\n", .{num});
            }
        }
        std.debug.assert(num2 > num1);
    }
    return count;
}

// ------------ Part 2 Solution ------------

pub fn part2(input: []const u8, _: Allocator) !usize {
    var iter = std.mem.splitScalar(u8, input, ',');
    var buf: [32]u8 = undefined;
    var count: usize = 0;
    while (iter.next()) |section| {
        var parts = std.mem.splitAny(u8, section, "-\n");
        const num1_s = parts.next().?;
        const num2_s = parts.next().?;

        // std.debug.print("Num1: {s}, num2: {s}\n", .{ num1_s, num2_s });

        if (num1_s.len == 0 or num2_s.len == 0) break;

        const num1: usize = try std.fmt.parseInt(usize, num1_s, 10);
        const num2: usize = try std.fmt.parseInt(usize, num2_s, 10);

        for (num1..num2 + 1) |num| {
            const num_s = try std.fmt.bufPrint(&buf, "{d}", .{num});
            if (isInvalid2(num_s)) {
                count += num;
                std.debug.print("Found invalid number: {d}\n", .{num});
            }
        }
        std.debug.assert(num2 > num1);
    }
    return count;
}

// ------------ Common Functions ------------

pub fn isInvalid(num_s: []const u8) bool {
    if (@mod(num_s.len, 2) == 1) return false;
    const half_len: usize = num_s.len / 2;
    const first = num_s[0..half_len];
    const second = num_s[half_len..];
    if (std.mem.eql(u8, first, second)) return true;
    return false;
}

pub fn isInvalid2(num_s: []const u8) bool {
    // if (@mod(num_s.len, 2) == 1) return false;
    const half_len: usize = num_s.len / 2;
    for (1..half_len + 1) |window| {
        if (repeats(num_s, window)) return true;
    }
    return false;
}

fn repeats(str: []const u8, window: usize) bool {
    if (@mod(str.len, window) != 0) return false;
    const num_parts = @divExact(str.len, window);
    const p1 = str[0..window];
    for (1..num_parts) |i| {
        if (!std.mem.eql(u8, p1, str[i * window .. (i + 1) * window])) {
            return false;
        }
    }
    return true;
}

test repeats {
    try std.testing.expect(repeats("999", 1));
    try std.testing.expect(repeats("123123", 3));
    try std.testing.expect(repeats("121212", 2));
    try std.testing.expect(repeats("35893589", 4));

    try std.testing.expect(!repeats("34343435", 2));
    try std.testing.expect(!repeats("35893580", 4));
}
