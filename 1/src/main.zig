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

    const answer: usize = 3;

    const alloc = std.testing.allocator;
    const res = try part1(Data.test_input, alloc);
    log.warn("[Test] Part 1: {d}", .{res});
    try std.testing.expectEqual(answer, res);
}

test "part2 test input" {
    const answer: usize = 6;

    const alloc = std.testing.allocator;
    const res = try part2(Data.test_input, alloc);
    log.warn("[Test] Part 2: {d}", .{res});
    try std.testing.expectEqual(answer, res);
}

// ------------ Part 1 Solution ------------

pub fn part1(input: []const u8, alloc: Allocator) !usize {
    _ = alloc;

    var value: i32 = 50;
    var lines = utils.lines(input);
    var count: usize = 0;
    while (lines.next()) |line| {
        if (line.len == 0) break;

        const amt: i32 = try std.fmt.parseInt(i32, line[1..], 10);

        if (line[0] == 'L') {
            value = @mod(value - amt, 100);
        } else if (line[0] == 'R') {
            value = @mod(value + amt, 100);
        }

        if (value == 0) {
            count += 1;
        }
    }

    return count;
}

// ------------ Part 2 Solution ------------

pub fn part2(input: []const u8, alloc: Allocator) !usize {
    _ = alloc;

    var value: i32 = 50;
    var lines = utils.lines(input);
    var count: usize = 0;
    while (lines.next()) |line| {
        if (line.len == 0) break;

        const amt: i32 = try std.fmt.parseInt(i32, line[1..], 10);

        const abs_amt: u32 = @abs(amt);
        for (0..abs_amt) |_| {
            if (line[0] == 'L') {
                value -= 1;
                if (value == 0) count += 1;
                if (value < 0) value = 99;
            } else if (line[0] == 'R') {
                value += 1;
                if (value > 99) value = 0;
                if (value == 0) count += 1;
            }
        }
    }

    return count;
}

// ------------ Common Functions ------------
