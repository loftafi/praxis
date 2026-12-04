/// Print `Parsing` struct contents to a string using a brief
/// condensed format, i.e. N-MSN
pub fn format(
    p: Parsing,
    b: *std.Io.Writer,
) (std.Io.Writer.Error || error{Incomplete})!void {
    switch (p.part_of_speech) {
        .unknown => {
            return;
        },
        .adverb => {
            try b.writeAll("Adverb");
            try writeFlag(p, b);
            return;
        },
        .comparative_adverb => {
            try b.writeAll("Adverb (Comparative)");
            return;
        },
        .superlative_adverb => {
            try b.writeAll("Adverb (Superlative)");
            return;
        },
        .conjunction => {
            try b.writeAll("Conjunction");
            try writeFlag(p, b);
            return;
        },
        .conditional => {
            try b.writeAll("Conditional");
            try writeFlag(p, b);
            return;
        },
        .particle => {
            try b.writeAll("Particle");
            try writeFlag(p, b);
            return;
        },
        .preposition => {
            try b.writeAll("Preposition");
            try writeFlag(p, b);
            return;
        },
        .interjection => {
            try b.writeAll("Interjection");
            try writeFlag(p, b);
            return;
        },
        .aramaic_transliteration => {
            try b.writeAll("Aramaic");
            return;
        },
        .hebrew_transliteration => {
            try b.writeAll("Hebrew");
            return;
        },
        .proper_noun => {
            if (p.indeclinable) {
                try b.writeAll("Proper Noun (Indeclinable)");
                return;
            }
        },
        .numeral => {
            if (p.indeclinable) {
                try b.writeAll("Number (Indeclinable)");
                return;
            }
        },
        .letter => {
            if (p.indeclinable) {
                try b.writeAll("Letter");
                return;
            }
        },
        .noun => {
            if (p.indeclinable) {
                try b.writeAll("Noun (Indeclinable)");
                return;
            }
        },
        else => {},
    }

    switch (p.part_of_speech) {
        .verb => {
            try b.writeAll("Verb");
            try writeVP(p, b);
            return;
        },
        .noun => {
            try b.writeAll("Noun");
            try writeCNG(p, b);
            try writeFlag(p, b);
            return;
        },
        .article => {
            try b.writeAll("Article");
            try writeCNG(p, b);
            try writeFlag(p, b);
            return;
        },
        .adjective => {
            try b.writeAll("Adjective");
            try writeCNG(p, b);
            try writeFlag(p, b);
            return;
        },
        .relative_pronoun => {
            try b.writeAll("Pronoun (Relative)");
            try writeCNG(p, b);
            return;
        },
        .reciprocal_pronoun => {
            try b.writeAll("Pronoun (Reciprocal)");
            try writeCNG(p, b);
            return;
        },
        .demonstrative_pronoun => {
            try b.writeAll("Pronoun (Demonstrative)");
            try writeCNG(p, b);
            try writeFlag(p, b);
            return;
        },
        .reflexive_pronoun => {
            try b.writeAll("Pronoun (Reflexive)");
            try writeFCNG(p, b);
            return;
        },
        .possessive_pronoun => {
            try b.writeAll("Pronoun (Possessive)");
            try writeRef(p, b);
            return;
        },
        .personal_pronoun => {
            try b.writeAll("Pronoun (Personal)");
            try writePersonalPronoun(p, b);
            try writeFlag(p, b);
            return;
        },
        .proper_noun => {
            if (p.indeclinable) {
                try b.writeAll("Proper Noun (Indeclinable)");
                try writeCNG(p, b);
                return;
            }
            try b.writeAll("Poper Noun");
            try writeCNG(p, b);
            return;
        },
        .pronoun => {
            if (p.correlative and p.interrogative) {
                try b.writeAll("Pronoun (Corr. and Inter.)");
                try writeCNG(p, b);
                return;
            }
            if (p.correlative) {
                try b.writeAll("Pronoun (Correlative)");
                try writeCNG(p, b);
                return;
            }
            if (p.interrogative) {
                try b.writeAll("Pronoun (Interrogative)");
                try writeCNG(p, b);
                return;
            }
            if (p.indefinite) {
                try b.writeAll("Pronoun (Indefinite)");
                try writeCNG(p, b);
                return;
            }
            try b.writeAll("Pronoun");
            try writeCNG(p, b);
            return;
        },
        .superlative_adverb => {
            try b.writeAll("Adverb (Superlative)");
            try writeFlag(p, b);
            return;
        },
        .superlative_noun => {
            try b.writeAll("Noun (Superlative)");
            try writeCNG(p, b);
            return;
        },
        .superlative_adjective => {
            try b.writeAll("Ajective (Superlative)");
            try writeCNG(p, b);
            return;
        },
        .comparative_adverb => {
            try b.writeAll("Adverv (Comparative)");
            try writeFlag(p, b);
            return;
        },
        .comparative_noun => {
            try b.writeAll("Noun (Comparative)");
            try writeCNG(p, b);
            return;
        },
        .comparative_adjective => {
            try b.writeAll("Adjective (Comparative)");
            try writeCNG(p, b);
            return;
        },
        else => {},
    }

    return;
}

inline fn writeFlag(p: Parsing, b: *std.Io.Writer) !void {
    if (p.correlative) {
        try b.writeAll(" (Correlative)");
    }
    if (p.crasis) {
        try b.writeAll(" Krasis");
    }
    if (p.negative) {
        try b.writeAll(" Negative");
    }
    if (p.interrogative) {
        try b.writeAll(" (Interrogative)");
    }
}

inline fn writePerson(
    p: Parsing,
    b: *std.Io.Writer,
) (std.Io.Writer.Error || error{Incomplete})!void {
    switch (p.person) {
        .first => try b.writeByte('1'),
        .second => try b.writeByte('2'),
        .third => try b.writeByte('3'),
        .unknown => return error.Incomplete,
    }
}

inline fn writePersonalPronoun(p: Parsing, b: *std.Io.Writer) std.Io.Writer.Error!void {
    switch (p.person) {
        .first => try b.writeAll(" 1"),
        .second => try b.writeAll(" 2"),
        else => {
            try writeCNG(p, b);
            return;
        },
    }
    switch (p.tense_form) {
        .ref_singular => try b.writeAll(" sing"),
        .ref_plural => try b.writeAll(" plur"),
        else => return,
    }
    switch (p.case) {
        .nominative => try b.writeAll(" nom"),
        .accusative => try b.writeAll(" acc"),
        .genitive => try b.writeAll(" gen"),
        .dative => try b.writeAll(" dat"),
        .vocative => try b.writeAll(" voc"),
        else => return,
    }
    return;
}

inline fn writeRef(p: Parsing, b: *std.Io.Writer) !void {
    switch (p.person) {
        .first => try b.writeAll(" 1"),
        .second => try b.writeAll(" 2"),
        .third => try b.writeAll(" 3"),
        else => return,
    }
    switch (p.tense_form) {
        .ref_singular => try b.writeAll("s"),
        .ref_plural => try b.writeAll("p"),
        else => return,
    }
    switch (p.case) {
        .nominative => try b.writeAll(" nom"),
        .accusative => try b.writeAll(" acc"),
        .genitive => try b.writeAll(" gen"),
        .dative => try b.writeAll(" dat"),
        .vocative => try b.writeAll(" voc"),
        else => return,
    }
    switch (p.number) {
        .singular => try b.writeAll(" sing"),
        .plural => try b.writeAll(" plur"),
        else => return,
    }
    switch (p.gender) {
        .masculine => try b.writeAll(" masc"),
        .feminine => try b.writeAll(" fem"),
        .neuter => try b.writeAll(" neut"),
        .masculine_feminine => try b.writeAll(" com"),
        .masculine_neuter => try b.writeAll(" com"),
        .masculine_feminine_neuter => try b.writeAll(" com"),
        .unknown => try b.writeAll(""), // U
    }
}

inline fn writeCNG(p: Parsing, b: *std.Io.Writer) !void {

    switch (p.gender) {
        .masculine => try b.writeAll(" masc"),
        .feminine => try b.writeAll(" fem"),
        .neuter => try b.writeAll(" neut"),
        .masculine_feminine => try b.writeAll(" com"),
        .masculine_neuter => try b.writeAll(" com"),
        .masculine_feminine_neuter => try b.writeAll(" com"),
        .unknown => {},
        //.unknown => try b.writeByte('U'),
    }

    switch (p.number) {
        .singular => try b.writeAll(" sing"),
        .plural => try b.writeAll(" plur"),
        else => return,
    }

    switch (p.case) {
        .nominative => try b.writeAll(" nom"),
        .accusative => try b.writeAll(" acc"),
        .genitive => try b.writeAll(" gen"),
        .dative => try b.writeAll(" dat"),
        .vocative => try b.writeAll(" voc"),
        else => return,
    }

}

inline fn writeFCNG(
    p: Parsing,
    b: *std.Io.Writer,
) (std.Io.Writer.Error || error{Incomplete})!void {
    if (p.person != .unknown) {
        try b.writeByte(' ');
    }
    try writePerson(p, b);
    switch (p.case) {
        .nominative => try b.writeAll("nom"),
        .accusative => try b.writeAll("acc"),
        .genitive => try b.writeAll("gen"),
        .dative => try b.writeAll("dat"),
        .vocative => try b.writeAll("voc"),
        else => return,
    }
    switch (p.number) {
        .singular => try b.writeAll(" sing"),
        .plural => try b.writeAll(" plur"),
        else => return,
    }
    switch (p.gender) {
        .masculine => try b.writeAll(" masc"),
        .feminine => try b.writeAll(" fem"),
        .neuter => try b.writeAll(" neut"),
        .masculine_feminine => try b.writeAll(" com"),
        .masculine_neuter => try b.writeAll(" com"),
        .masculine_feminine_neuter => try b.writeAll(" com"),
        .unknown => try b.writeAll(""),
    }
}

inline fn writeVP(p: Parsing, b: *std.Io.Writer) !void {
    switch (p.person) {
        .first => try b.writeAll(" 1"),
        .second => try b.writeAll(" 2"),
        .third => try b.writeAll(" 3"),
        else => return,
    }
    switch (p.number) {
        .singular => try b.writeAll(" sing"),
        .plural => try b.writeAll(" plur"),
        else => return,
    }

    switch (p.tense_form) {
        .present => try b.writeAll(" pres"),
        .imperfect => try b.writeAll(" imperf"),
        .future => try b.writeAll(" fut"),
        .aorist => try b.writeAll(" aor"),
        .perfect => try b.writeAll(" perf"),
        .pluperfect => try b.writeAll(" pluperf"),
        .second_aorist => try b.writeAll(" aor"),
        .second_future => try b.writeAll(" fut"),
        .second_perfect => try b.writeAll(" perf"),
        .second_pluperfect => try b.writeAll(" pluperf"),
        else => return,
    }
    switch (p.voice) {
        .active => try b.writeAll(" act"),
        .middle => try b.writeAll(" mid"),
        .passive => try b.writeAll(" pass"),
        .middle_or_passive => try b.writeAll(" mid/pass"),
        .middle_deponent => try b.writeAll(" mid"),
        .passive_deponent => try b.writeAll(" pass"),
        .middle_or_passive_deponent => try b.writeAll(" mid/pass"),
        else => return,
    }
    switch (p.mood) {
        .indicative => try b.writeAll(" indic"),
        .subjunctive => try b.writeAll(" subj"),
        .optative => try b.writeAll(" opt"),
        .imperative => try b.writeAll(" imper"),
        .infinitive => {
            try b.writeAll(" infin");
            return;
        },
        .participle => {
            try b.writeAll(" part");
            try writeCNG(p, b);
            return;
        },
        else => return,
    }

}

const std = @import("std");

const Parsing = @import("parsing.zig").Parsing;
