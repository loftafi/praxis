const std = @import("std");

/// Packs parsing information about a Koine Greek or
/// Biblical Hebrew word into a u32.
pub const Parsing = packed struct(u32) {
    part_of_speech: PartOfSpeech = .unknown,
    tense_form: TenseForm = .unknown,
    mood: Mood = .unknown,
    gender: Gender = .unknown,
    voice: Voice = .unknown,
    case: Case = .unknown,
    person: Person = .unknown,
    number: Number = .unknown,
    interrogative: bool = false,
    negative: bool = false,
    correlative: bool = false,
    indefinite: bool = false,
    indeclinable: bool = false,
    crasis: bool = false,
    unused: bool = false,

    pub const default: Parsing = @bitCast(@as(u32, 0));

    pub const PartOfSpeech = @import("part_of_speech.zig").PartOfSpeech;

    pub const TenseForm = enum(u4) {
        unknown = 0,
        present = 1,
        future = 2,
        aorist = 3,
        imperfect = 4,
        perfect = 5,
        pluperfect = 6,
        second_future = 7,
        second_aorist = 8,
        second_perfect = 9,
        second_pluperfect = 10,
        // Pack in some non verb field data
        ref_singular = 11,
        ref_plural = 12,
    };

    pub const Voice = enum(u3) {
        unknown = 0,
        active = 1,
        middle = 2,
        passive = 3,
        middle_or_passive = 4,
        middle_deponent = 5,
        passive_deponent = 6,
        middle_or_passive_deponent = 7,
    };

    pub const Mood = enum(u3) {
        unknown = 0,
        indicative = 1,
        subjunctive = 2,
        optative = 3,
        imperative = 4,
        infinitive = 5,
        participle = 6,
    };

    pub const Person = enum(u2) {
        unknown = 0,
        first = 1,
        second = 2,
        third = 3,
    };

    pub const Number = enum(u2) {
        unknown = 0,
        singular = 1,
        dual = 2,
        plural = 3,
    };

    pub const Case = enum(u3) {
        unknown = 0,
        nominative = 1,
        accusative = 2,
        genitive = 3,
        dative = 4,
        vocative = 5,
    };

    pub const Gender = enum(u3) {
        unknown = 0,
        masculine = 1,
        feminine = 2,
        masculine_feminine = 3,
        neuter = 4,
        masculine_neuter = 5,
        masculine_feminine_neuter = 7,

        pub fn from_u8(gender: u8) !Gender {
            return switch (gender) {
                0 => .unknown,
                1 => .masculine,
                2 => .feminine,
                3 => .masculine_feminine,
                4 => .neuter,
                5 => .masculine_neuter,
                7 => .masculine_feminine_neuter,
                else => {
                    std.log.debug("parse({d}) invalid gender u8", .{gender});
                    return error.InvalidGender;
                },
            };
        }

        pub fn articles(self: Gender) []const u8 {
            return switch (self) {
                .unknown => "",
                .masculine => "ὁ",
                .feminine => "ἡ",
                .masculine_feminine => "ὁ ἡ",
                .neuter => "τό",
                .masculine_neuter => "ὁ τό",
                .masculine_feminine_neuter => "ὁ ἡ τό",
            };
        }

        pub fn parse(value: []const u8) error{InvalidGender}!Gender {
            if (std.mem.eql(u8, value, "")) {
                return .unknown;
            }
            if (std.mem.eql(u8, value, "ὁ")) {
                return .masculine;
            }
            if (std.mem.eql(u8, value, "ἡ")) {
                return .feminine;
            }
            if (std.mem.eql(u8, value, "τό")) {
                return .neuter;
            }
            if (std.mem.eql(u8, value, "τὸ")) {
                return .neuter;
            }
            if (std.mem.eql(u8, value, "ὁ ἡ") or std.mem.eql(u8, value, "ὁ,ἡ")) {
                return .masculine_feminine;
            }
            if (std.mem.eql(u8, value, "ὁ τό") or std.mem.eql(u8, value, "ὁ,τό")) {
                return .masculine_neuter;
            }
            if (std.mem.eql(u8, value, "ὁ ἡ τό") or std.mem.eql(u8, value, "ὁ,ἡ,τό")) {
                return .masculine_feminine_neuter;
            }
            std.log.debug("parse(\"{s}\") invalid gender", .{value});
            return error.InvalidGender;
        }

        pub fn english(self: Gender) []const u8 {
            switch (self) {
                .masculine => "masculine",
                .feminine => "feminine",
                .masculine_feminine => "masculine_feminine",
                .masculine_feminine_neuter => "masculine_feminine_neuter",
                .neuter => "neuter",
                .masculine_neuter => "masculine_neuter",
                .unknown => "",
            }
        }
    };

    // Return the capitalised English name for the part of
    // speech. i.e. "Proper Noun"
    pub fn english_part_of_speech(parsing: Parsing) []const u8 {
        return switch (parsing.part_of_speech) {
            .unknown => "",
            .particle => {
                if (parsing.interrogative) {
                    return "Interrogative Particle";
                }
                return "Particle";
            },
            .verb => "Verb",
            .noun => "Noun",
            .adjective => "Adjective",
            .adverb => "Adverb",
            .conjunction => "Conjunction",
            .proper_noun => {
                if (parsing.interrogative) {
                    return "Interrogative Proper Noun";
                }
                if (parsing.indeclinable) {
                    return "Indeclinable Proper Noun";
                }
                return "Proper Noun";
            },
            .preposition => "Preposition",
            .conditional => "Conditional",
            .article => "Definite Article",
            .interjection => "Interjection",
            .pronoun => {
                if (parsing.interrogative) {
                    return "Interrogative Pronoun";
                }
                if (parsing.indefinite) {
                    return "Indefinite Pronoun";
                }
                return "Pronoun";
            },
            .personal_pronoun => "Personal Pronoun",
            .relative_pronoun => "Relative Pronoun",
            .reciprocal_pronoun => "Reciprocal Pronoun",
            .demonstrative_pronoun => "Demonstrative Pronoun",
            .reflexive_pronoun => "Reflexive Pronoun",
            .possessive_pronoun => "Possessive Pronoun",
            .transliteration => "Transliteration",
            .hebrew_transliteration => "Hebrew Transliteration",
            .aramaic_transliteration => "Aramaic Transliteration",
            .numeral => "Numeral",
            .letter => "Letter",
            .superlative_noun => "Superlative Noun",
            .superlative_adverb => "Superlative Adverb",
            .superlative_adjective => "Superlative Adjective",
            .comparative_noun => "Comparative Noun",
            .comparative_adverb => "Comparative Adverb",
            .comparative_adjective => "Comparative Adjective",
        };
    }

    // Return a capitalised English name for the part of
    // speech with without spaces. i.e. ProperNoun"
    pub fn english_part_of_speech_label(parsing: Parsing) []const u8 {
        return switch (parsing.part_of_speech) {
            .unknown => "Unknown",
            .particle => {
                if (parsing.interrogative) {
                    return "InterrogativeParticle";
                }
                return "Particle";
            },
            .verb => "Verb",
            .noun => "Noun",
            .adjective => "Adjective",
            .article => "DefiniteArticle",
            .adverb => "Adverb",
            .pronoun => {
                if (parsing.interrogative) {
                    return "InterrogativePronoun";
                }
                if (parsing.indefinite) {
                    return "IndefinitePronoun";
                }
                return "Pronoun";
            },
            .preposition => "Preposition",
            .conjunction => "Conjunction",
            .conditional => "Conditional",
            .interjection => "Interjection",
            .relative_pronoun => "RelativePronoun",
            .reciprocal_pronoun => "ReciprocalPronoun",
            .demonstrative_pronoun => "DemonstrativePronoun",
            .reflexive_pronoun => "ReflexivePronoun",
            .possessive_pronoun => "PosessivePronoun",
            .personal_pronoun => "PersonalPronoun",
            .proper_noun => {
                if (parsing.interrogative) {
                    return "InterrogativeProperNoun";
                }
                if (parsing.indeclinable) {
                    return "IndeclinableProperNoun";
                }
                return "ProperNoun";
            },
            .superlative_noun => "SuperlativeNoun",
            .superlative_adjective => "SuperlativeAdjective",
            .comparative_noun => "ComparativeNoun",
            .comparative_adjective => "ComparativeAdjective",
            .transliteration => "HebrewTransliteration",
            .hebrew_transliteration => "HebrewTransliteration",
            .aramaic_transliteration => "AramaicTransliteration",
            .numeral => "Numeral",
            .letter => "Letter",
            else => "",
        };
    }

    pub const Error = error{
        Incomplete,
        UnknownPartOfSpeech,
        UnknownCase,
        UnknownNumber,
        UnknownGender,
        UnknownPerson,
        UnknownTenseForm,
        UnknownVoice,
        UnknownMood,
        UnrecognisedValue,
        InvalidParsing,
    };

    /// Print a `Parsing` struct into a writer and print `[incomplete]`
    /// if the parsing data is in an invalid state.
    pub fn format(
        parsing: Parsing,
        writer: *std.Io.Writer,
    ) (std.Io.Writer.Error)!void {
        parsing.string(writer) catch |e| {
            if (e == error.Incomplete)
                try writer.writeAll("[incomplete]");
        };
    }

    pub fn string(
        p: Parsing,
        b: *std.Io.Writer,
    ) (std.Io.Writer.Error || error{Incomplete})!void {
        return @import("parsing_short.zig").format(p, b);
    }

    pub fn extendedString(
        p: Parsing,
        b: *std.Io.Writer,
    ) (std.Io.Writer.Error || error{Incomplete})!void {
        return @import("parsing_extended.zig").format(p, b);
    }

    pub fn extendedFormat(
        p: Parsing,
    ) struct {
        p: Parsing,
        pub fn format(pi: @This(), writer: *std.Io.Writer) std.Io.Writer.Error!void {
            @import("parsing_extended.zig").format(pi.p, writer) catch |e| switch (e) {
                error.Incomplete => {},
                else => |x| return x,
            };
        }
    } {
        return .{ .p = p };
    }
};

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const expectError = std.testing.expectError;
const expectEqualStrings = std.testing.expectEqualStrings;

test "parsing_format" {
    const gpa = std.testing.allocator;
    var out = std.Io.Writer.Allocating.init(gpa);
    defer out.deinit();

    // Some basic sanity checks.
    {
        out.clearRetainingCapacity();
        try (Parsing{
            .part_of_speech = .noun,
            .case = .nominative,
            .number = .singular,
            .gender = .masculine,
        }).string(&out.writer);
        try expectEqualStrings("N-NSM", out.written());
    }

    {
        out.clearRetainingCapacity();
        const ct = try std.fmt.allocPrint(gpa, "{f}", .{Parsing{
            .part_of_speech = .noun,
            .case = .nominative,
            .number = .singular,
            .gender = .masculine,
        }});
        defer gpa.free(ct);
        try expectEqualStrings("N-NSM", ct);
    }
}

test "extendedString" {
    const gpa = std.testing.allocator;
    var out = std.Io.Writer.Allocating.init(gpa);
    defer out.deinit();

    out.clearRetainingCapacity();
    try (Parsing{
        .part_of_speech = .noun,
        .case = .nominative,
        .number = .singular,
        .gender = .masculine,
    }).extendedString(&out.writer);
    try expectEqualStrings("Noun masc sing nom", out.written());
}

test "extendedFormat" {
    const gpa = std.testing.allocator;
    var out = std.Io.Writer.Allocating.init(gpa);
    defer out.deinit();

    out.clearRetainingCapacity();
    var p = Parsing{
        .part_of_speech = .noun,
        .case = .nominative,
        .number = .singular,
        .gender = .masculine,
    };
    try out.writer.print("{f}", .{p.extendedFormat()});
    try expectEqualStrings("Noun masc sing nom", out.written());

    out.clearRetainingCapacity();
    p = Parsing{
        .part_of_speech = .verb,
        .person = .third,
        .number = .singular,
        .tense_form = .imperfect,
        .voice = .middle,
        .mood = .indicative,
    };
    try out.writer.print("{f}", .{p.extendedFormat()});
    try expectEqualStrings("Verb 3 sing imperf mid indic", out.written());
}

test "simple byz string tests" {
    const gpa = std.testing.allocator;
    var out = std.Io.Writer.Allocating.init(gpa);
    defer out.deinit();

    // Some basic sanity checks.
    {
        out.clearRetainingCapacity();
        try (Parsing{
            .part_of_speech = .noun,
            .case = .nominative,
            .number = .singular,
            .gender = .masculine,
        }).string(&out.writer);
        try expectEqualStrings("N-NSM", out.written());
    }

    {
        out.clearRetainingCapacity();
        try (Parsing{
            .part_of_speech = .adjective,
            .case = .genitive,
            .number = .plural,
            .gender = .feminine,
        }).string(&out.writer);
        try expectEqualStrings("A-GPF", out.written());
    }

    {
        out.clearRetainingCapacity();
        const p = Parsing{
            .part_of_speech = .verb,
            .tense_form = .present,
            .voice = .active,
            .mood = .indicative,
            .person = .first,
            .number = .plural,
        };
        try p.string(&out.writer);
        try expectEqualStrings("V-PAI-1P", out.written());
    }

    {
        out.clearRetainingCapacity();
        const p = Parsing{
            .part_of_speech = .personal_pronoun,
            .case = .nominative,
            .person = .first,
            .tense_form = .ref_singular,
        };
        try p.string(&out.writer);
        try expectEqualStrings("P-1NS", out.written());
    }
}

test "packed parsing" {
    var p: Parsing = .{
        .part_of_speech = .noun,
    };
    p.person = .first;
    var p2: Parsing = .{};
    p2.person = .first;
}
