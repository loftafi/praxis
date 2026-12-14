///! A list of example words that might be used to translate
///! a word in one language into another language.

/// A list of example words that might be used to translate
/// a word in one language into another language.
///
/// For example: περιπατῶ might be translated into English as
/// "I walk," or "I live."
const Gloss = @This();

lang: Lang,
entries: std.ArrayList([]const u8),

pub fn create(allocator: Allocator) error{OutOfMemory}!*Gloss {
    var gloss = try allocator.create(Gloss);
    errdefer allocator.destroy(gloss);
    gloss.init();
    return gloss;
}

pub fn destroy(self: *Gloss, arena: Allocator) void {
    self.deinit(arena);
    arena.destroy(self);
}

pub fn init(self: *Gloss) void {
    self.* = .{
        .lang = Lang.unknown,
        .entries = .empty,
    };
}

pub fn deinit(self: *Gloss, arena: Allocator) void {
    for (self.entries.items) |*gloss| {
        arena.free(gloss.*);
    }
    self.entries.deinit(arena);
    self.* = undefined;
}

/// Copy fields from one Form struct to another, including creating
/// new unique memory allocations of strings and arrays.
pub fn clone(self: *const Gloss, allocator: Allocator) error{OutOfMemory}!*Gloss {
    var gloss = try allocator.create(Gloss);
    errdefer allocator.destroy(gloss);
    gloss.init();
    gloss.lang = self.lang;
    for (self.entries.items) |entry|
        try gloss.entries.append(allocator, try allocator.dupe(u8, entry));
    return gloss;
}

// Add a gloss
pub fn add(self: *Gloss, arena: Allocator, gloss: []const u8) error{OutOfMemory}!void {
    try self.entries.append(arena, try arena.dupe(u8, gloss));
}

pub fn glosses(self: *Gloss) []const []const u8 {
    return self.entries.items;
}

pub fn string(
    self: *const Gloss,
    out: *std.Io.Writer,
) (std.Io.Writer.Error)!void {
    var last: u8 = 0;
    for (self.entries.items, 0..) |gloss, i| {
        if (i == 0) {} else {
            try out.writeAll(", ");
        }
        try out.writeAll(gloss);
        if (gloss.len == 0) {
            last = 0;
        } else {
            last = gloss[gloss.len - 1];
        }
    }
    if (last != 0 and last != '.' and last != ';' and last != ')' and last != ',' and last != '?') {
        try out.writeByte('.');
    }
}

pub fn writeBinary(
    self: *const Gloss,
    writer: *std.Io.Writer,
) (std.Io.Writer.Error)!void {
    try writer.writeByte(@backingInt(self.lang));
    for (self.entries.items) |g| {
        try writer.writeAll(g);
        try writer.writeByte(0);
    }
    try writer.writeByte(0);
}

/// Read fields separated by : until an ending character.
/// Example: en:untie:release:loose#ru:развязывать:освобождать:разрушать
pub fn readText(self: *Gloss, arena: Allocator, t: *Parser) error{OutOfMemory}!void {
    var start = t.index;
    while (true) {
        const c = t.peek();
        if (c == '\n' or c == '\t' or c == '|' or c == 0 or c == '#' or c == ':') {
            const field = t.data[start..t.index];
            if (self.lang == .unknown) {
                self.lang = Lang.parseCode(field);
            } else if (field.len > 0) {
                try self.add(arena, field);
            }
            if (c != ':') {
                // The : means continue reading another field,
                // but anything else ends the loop.
                return;
            }
            _ = t.next(); // Consume the :
            start = t.index; // Start at the next item
            continue;
        }
        _ = t.next();
    }
}

pub fn writeText(self: *const Gloss, writer: anytype) !void {
    try writer.writeAll(self.lang.code());
    try writer.writeByte(':');
    for (self.entries.items, 0..) |token, i| {
        if (i > 0) try writer.writeByte(':');
        try writer.writeAll(token);
    }
}

pub fn readTextGlosses(
    arena: Allocator,
    t: *Parser,
    entries: *std.ArrayList(*Gloss),
) error{OutOfMemory}!void {
    var c = t.peek();
    var loc = t.index;
    while (c != '|' and c != 0) {
        const gloss = try Gloss.create(arena);
        errdefer gloss.destroy(arena);
        try gloss.readText(arena, t);
        try entries.append(arena, gloss);
        c = t.peek();
        if (t.index == loc) break;
        if (c == '#') {
            c = t.next();
            c = t.peek();
        }
        loc = t.index;
    }
}

pub fn writeTextGlosses(
    writer: *std.Io.Writer,
    entries: *const std.ArrayList(*Gloss),
) std.Io.Writer.Error!void {
    for (entries.items, 0..) |gloss, i| {
        if (i > 0) try writer.writeByte('#');
        try gloss.writeText(writer);
    }
}

pub fn readBinaryGlosses(
    arena: Allocator,
    t: *BinaryReader,
    entries: *std.ArrayList(*Gloss),
) !void {
    const gloss_count = try t.u16();
    for (0..gloss_count) |_| {
        const gloss = try Gloss.create(arena);
        errdefer gloss.destroy(arena);
        gloss.lang = Lang.from_u8(try t.u8()) catch |e| {
            std.debug.print("invalid language {d} at {d}\n", .{ t.data[t.index - 1], t.index - 1 });
            return e;
        };
        while (true) {
            if (t.peek() == RS or t.peek() == 0) {
                break;
            }
            const entry = try t.string();
            try gloss.add(arena, entry);
        }
        if (t.peek() != RS) {
            std.debug.print("expected RS, found: {}", .{t.peek()});
            return error.InvalidDictionaryFile;
        }
        _ = try t.u8();
        try entries.append(arena, gloss);
    }
}

const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;
const Lang = @import("lang.zig").Lang;
const Parser = @import("Parser.zig");
const BinaryReader = @import("binary_reader.zig");
const BinaryWriter = @import("binary_writer.zig");
const RS = BinaryWriter.RS;
const US = BinaryWriter.US;

const eql = @import("std").mem.eql;
const expect = std.testing.expect;
const expectEqualDeep = std.testing.expectEqualDeep;
const expectEqual = std.testing.expectEqual;
const expectEqualStrings = std.testing.expectEqualStrings;

test "read_gloss" {
    const allocator = std.testing.allocator;

    var data = Parser.init("en:fish:cat#ko:apple|");
    var gloss = try Gloss.create(allocator);
    defer gloss.destroy(allocator);
    try gloss.readText(allocator, &data);
    try expectEqual(Lang.english, gloss.lang);
    try expectEqual(2, gloss.glosses().len);
    try expectEqualStrings("fish", gloss.glosses()[0]);
    try expectEqualStrings("cat", gloss.glosses()[1]);
    try expect(data.consume_if('#'));

    var gloss2 = try Gloss.create(allocator);
    defer gloss2.destroy(allocator);
    try gloss2.readText(allocator, &data);
    try expectEqual(Lang.korean, gloss2.lang);
    try expectEqual(1, gloss2.glosses().len);
    try expectEqualStrings("apple", gloss2.glosses()[0]);
    try expect(data.consume_if('|'));

    var out = std.Io.Writer.Allocating.init(allocator);
    defer out.deinit();
    try gloss.writeText(&out.writer);
    try expectEqualStrings("en:fish:cat", out.written());
}

test "read_bad_gloss1" {
    var data = Parser.init("en:fish,cat|");
    var gloss = try Gloss.create(std.testing.allocator);
    defer gloss.destroy(std.testing.allocator);
    try gloss.readText(std.testing.allocator, &data);
    try expectEqual(Lang.english, gloss.lang);
    try expectEqual(1, gloss.glosses().len);
    try expectEqualStrings("fish,cat", gloss.glosses()[0]);
    try expect(data.consume_if('|'));
}

test "read_bad_gloss2" {
    var data = Parser.init("en:fish,cat#|");
    var gloss = try Gloss.create(std.testing.allocator);
    defer gloss.destroy(std.testing.allocator);
    try gloss.readText(std.testing.allocator, &data);
    try expectEqual(Lang.english, gloss.lang);
    try expectEqual(1, gloss.glosses().len);
    try expectEqualStrings("fish,cat", gloss.glosses()[0]);
    try expect(data.consume_if('#'));
}

test "read_bad_gloss3" {
    var data = Parser.init("en:|");
    var gloss = try Gloss.create(std.testing.allocator);
    defer gloss.destroy(std.testing.allocator);
    try gloss.readText(std.testing.allocator, &data);
    try expectEqual(Lang.english, gloss.lang);
    try expectEqual(0, gloss.glosses().len);
    try expect(data.consume_if('|'));
}

test "read_bad_gloss4" {
    var data = Parser.init("en|");
    var gloss = try Gloss.create(std.testing.allocator);
    defer gloss.destroy(std.testing.allocator);
    try gloss.readText(std.testing.allocator, &data);
    try expectEqual(Lang.english, gloss.lang);
    try expectEqual(0, gloss.glosses().len);
    try expect(data.consume_if('|'));
}

test "read_bad_gloss5" {
    var data = Parser.init("true|");
    var gloss = try Gloss.create(std.testing.allocator);
    defer gloss.destroy(std.testing.allocator);
    try gloss.readText(std.testing.allocator, &data);
    try expectEqual(Lang.unknown, gloss.lang);
    try expectEqual(0, gloss.glosses().len);
    try expect(data.consume_if('|'));
}

test "read_bad_gloss6" {
    var data = Parser.init("en:fish,cat::a|");
    var gloss = try Gloss.create(std.testing.allocator);
    defer gloss.destroy(std.testing.allocator);
    try gloss.readText(std.testing.allocator, &data);
    try expectEqual(Lang.english, gloss.lang);
    try expectEqual(2, gloss.glosses().len);
    try expectEqualStrings("fish,cat", gloss.glosses()[0]);
    try expectEqualStrings("a", gloss.glosses()[1]);
    try expect(data.consume_if('|'));
}

test "gloss_alloc" {
    var data = Parser.init("en:fish:cat#ko:apple|");
    var gloss = try Gloss.create(std.testing.allocator);
    defer gloss.destroy(std.testing.allocator);
    try gloss.readText(std.testing.allocator, &data);
    try expectEqual(2, gloss.glosses().len);
    try expectEqualStrings("fish", gloss.glosses()[0]);
    try expectEqualStrings("cat", gloss.glosses()[1]);
}

test "gloss_clone" {
    const allocator = std.testing.allocator;

    var data = Parser.init("en:fish:cat#ko:apple|");
    var gloss = try Gloss.create(allocator);
    defer gloss.destroy(allocator);
    try gloss.readText(std.testing.allocator, &data);

    var gloss2 = try gloss.clone(allocator);
    defer gloss2.destroy(allocator);

    try expectEqual(gloss.lang, gloss2.lang);
    try expectEqual(gloss.glosses().len, gloss2.glosses().len);
    try expect(gloss.glosses()[0].ptr != gloss2.glosses()[0].ptr);
    try expect(gloss.glosses()[1].ptr != gloss2.glosses()[1].ptr);
}

test "read_text_glosses" {
    const allocator = std.testing.allocator;
    var data = Parser.init("en:Aaron#zh:亞倫#es:Aarón||person|");
    var list: std.ArrayList(*Gloss) = .empty;
    errdefer list.deinit(allocator);
    try readTextGlosses(allocator, &data, &list);
    try expectEqual(3, list.items.len);
    try expectEqual(Lang.english, list.items[0].lang);
    try expectEqual(Lang.chinese, list.items[1].lang);
    try expectEqual(Lang.spanish, list.items[2].lang);

    var out = std.Io.Writer.Allocating.init(allocator);
    defer out.deinit();
    try writeTextGlosses(&out.writer, &list);
    try expectEqualStrings("en:Aaron#zh:亞倫#es:Aarón", out.written());

    for (list.items) |i| {
        i.destroy(allocator);
    }
    list.deinit(allocator);
}

test "gloss_read_write_bytes" {
    const allocator = std.testing.allocator;

    var gloss = try Gloss.create(allocator);
    defer gloss.destroy(allocator);
    gloss.lang = .hebrew;
    try gloss.add(allocator, "ar");
    try gloss.add(allocator, "ci");

    var buffer = std.Io.Writer.Allocating.init(allocator);
    defer buffer.deinit();
    try gloss.writeBinary(&buffer.writer);
    const out = buffer.written();

    try expectEqual(8, out.len);
    try expectEqual(@backingInt(Lang.hebrew), out[0]);
    try expectEqual('a', out[1]);
    try expectEqual('r', out[2]);
    try expectEqual(0, out[3]);
    try expectEqual('c', out[4]);
    try expectEqual('i', out[5]);
    try expectEqual(0, out[6]);
    try expectEqual(0, out[7]);
}

test "test_gloss_string" {
    const allocator = std.testing.allocator;
    var out = std.Io.Writer.Allocating.init(allocator);
    defer out.deinit();
    var gloss = try Gloss.create(allocator);
    defer gloss.destroy(allocator);
    gloss.lang = .hebrew;
    try gloss.add(allocator, "ar");
    try gloss.add(allocator, "ci");
    try gloss.string(&out.writer);
    try expectEqualStrings("ar, ci.", out.written());
    out.clearRetainingCapacity();

    try gloss.add(allocator, "art.");
    try gloss.string(&out.writer);
    try expectEqualStrings("ar, ci, art.", out.written());
    out.clearRetainingCapacity();

    try gloss.add(allocator, "(small)");
    try gloss.string(&out.writer);
    try expectEqualStrings("ar, ci, art., (small)", out.written());
    out.clearRetainingCapacity();
}
