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
            try b.writeAll("ADV");
            try append_flag(p, b);
            return;
        },
        .comparative_adverb => {
            try b.writeAll("ADV-C");
            return;
        },
        .superlative_adverb => {
            try b.writeAll("ADV-S");
            return;
        },
        .conjunction => {
            try b.writeAll("CONJ");
            try append_flag(p, b);
            return;
        },
        .conditional => {
            try b.writeAll("COND");
            try append_flag(p, b);
            return;
        },
        .particle => {
            try b.writeAll("PRT");
            try append_flag(p, b);
            return;
        },
        .preposition => {
            try b.writeAll("PREP");
            try append_flag(p, b);
            return;
        },
        .interjection => {
            try b.writeAll("INJ");
            try append_flag(p, b);
            return;
        },
        .aramaic_transliteration => {
            try b.writeAll("ARAM");
            return;
        },
        .hebrew_transliteration => {
            try b.writeAll("HEB");
            return;
        },
        .proper_noun => {
            if (p.indeclinable) {
                try b.writeAll("N-PRI");
                return;
            }
        },
        .numeral => {
            if (p.indeclinable) {
                try b.writeAll("A-NUI");
                return;
            }
        },
        .letter => {
            if (p.indeclinable) {
                try b.writeAll("N-LI");
                return;
            }
        },
        .noun => {
            if (p.indeclinable) {
                try b.writeAll("N-OI");
                return;
            }
        },
        else => {},
    }

    switch (p.part_of_speech) {
        .verb => {
            try b.writeByte('V');
            try append_vp(p, b);
            return;
        },
        .noun => {
            try b.writeByte('N');
            try append_cng(p, b);
            try append_flag(p, b);
            return;
        },
        .article => {
            try b.writeByte('T');
            try append_cng(p, b);
            try append_flag(p, b);
            return;
        },
        .adjective => {
            try b.writeByte('A');
            try append_cng(p, b);
            try append_flag(p, b);
            return;
        },
        .relative_pronoun => {
            try b.writeByte('R');
            try append_cng(p, b);
            return;
        },
        .reciprocal_pronoun => {
            try b.writeByte('C');
            try append_cng(p, b);
            return;
        },
        .demonstrative_pronoun => {
            try b.writeByte('D');
            try append_cng(p, b);
            try append_flag(p, b);
            return;
        },
        .reflexive_pronoun => {
            try b.writeByte('F');
            try append_fcng(p, b);
            return;
        },
        .possessive_pronoun => {
            try b.writeByte('S');
            try append_ref(p, b);
            return;
        },
        .personal_pronoun => {
            try b.writeByte('P');
            try append_personal_pronoun(p, b);
            try append_flag(p, b);
            return;
        },
        .proper_noun => {
            if (p.indeclinable) {
                try b.writeAll("IPN");
                try append_cng(p, b);
                return;
            }
            try b.writeAll("PN");
            try append_cng(p, b);
            return;
        },
        .pronoun => {
            if (p.correlative and p.interrogative) {
                try b.writeAll("Q");
                try append_cng(p, b);
                return;
            }
            if (p.correlative) {
                try b.writeAll("K");
                try append_cng(p, b);
                return;
            }
            if (p.interrogative) {
                try b.writeAll("I");
                try append_cng(p, b);
                return;
            }
            if (p.indefinite) {
                try b.writeAll("X");
                try append_cng(p, b);
                return;
            }
            try b.writeAll("O");
            try append_cng(p, b);
            return;
        },
        .superlative_adverb => {
            try b.writeAll("ADV-S");
            try append_flag(p, b);
            return;
        },
        .superlative_noun => {
            try b.writeAll("N");
            try append_cng(p, b);
            try b.writeAll("-S");
            return;
        },
        .superlative_adjective => {
            try b.writeAll("A");
            try append_cng(p, b);
            try b.writeAll("-S");
            return;
        },
        .comparative_adverb => {
            try b.writeAll("ADV-C");
            try append_flag(p, b);
            return;
        },
        .comparative_noun => {
            try b.writeByte('N');
            try append_cng(p, b);
            try b.writeAll("-C");
            return;
        },
        .comparative_adjective => {
            try b.writeByte('A');
            try append_cng(p, b);
            try b.writeAll("-C");
            return;
        },
        else => {},
    }

    return;
}

inline fn append_flag(p: Parsing, b: *std.Io.Writer) !void {
    if (p.correlative) {
        try b.writeAll("-K");
    }
    if (p.crasis) {
        try b.writeAll("-K");
    }
    if (p.negative) {
        try b.writeAll("-N");
    }
    if (p.interrogative) {
        try b.writeAll("-I");
    }
}

inline fn append_person(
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

inline fn append_personal_pronoun(p: Parsing, b: *std.Io.Writer) std.Io.Writer.Error!void {
    switch (p.person) {
        .first => try b.writeAll("-1"),
        .second => try b.writeAll("-2"),
        else => {
            try append_cng(p, b);
            return;
        },
    }
    switch (p.case) {
        .nominative => try b.writeByte('N'),
        .accusative => try b.writeByte('A'),
        .genitive => try b.writeByte('G'),
        .dative => try b.writeByte('D'),
        .vocative => try b.writeByte('V'),
        else => return,
    }
    switch (p.tense_form) {
        .ref_singular => try b.writeByte('S'),
        .ref_plural => try b.writeByte('P'),
        else => return,
    }
    return;
}

inline fn append_ref(p: Parsing, b: *std.Io.Writer) !void {
    switch (p.person) {
        .first => try b.writeAll("-1"),
        .second => try b.writeAll("-2"),
        .third => try b.writeAll("-3"),
        else => return,
    }
    switch (p.tense_form) {
        .ref_singular => try b.writeAll("S"),
        .ref_plural => try b.writeAll("P"),
        else => return,
    }
    switch (p.case) {
        .nominative => try b.writeAll("N"),
        .accusative => try b.writeAll("A"),
        .genitive => try b.writeAll("G"),
        .dative => try b.writeAll("D"),
        .vocative => try b.writeAll("V"),
        else => return,
    }
    switch (p.number) {
        .singular => try b.writeByte('S'),
        .plural => try b.writeByte('P'),
        else => return,
    }
    switch (p.gender) {
        .masculine => try b.writeByte('M'),
        .feminine => try b.writeByte('F'),
        .neuter => try b.writeByte('N'),
        .masculine_feminine => try b.writeByte('C'),
        .masculine_neuter => try b.writeByte('C'),
        .masculine_feminine_neuter => try b.writeByte('C'),
        .unknown => try b.writeByte('U'),
    }
}

inline fn append_cng(p: Parsing, b: *std.Io.Writer) !void {
    switch (p.case) {
        .nominative => try b.writeAll("-N"),
        .accusative => try b.writeAll("-A"),
        .genitive => try b.writeAll("-G"),
        .dative => try b.writeAll("-D"),
        .vocative => try b.writeAll("-V"),
        else => return,
    }
    switch (p.number) {
        .singular => try b.writeByte('S'),
        .plural => try b.writeByte('P'),
        else => return,
    }
    switch (p.gender) {
        .masculine => try b.writeByte('M'),
        .feminine => try b.writeByte('F'),
        .neuter => try b.writeByte('N'),
        .masculine_feminine => try b.writeByte('C'),
        .masculine_neuter => try b.writeByte('C'),
        .masculine_feminine_neuter => try b.writeByte('C'),
        .unknown => {},
        //.unknown => try b.writeByte('U'),
    }
}

inline fn append_fcng(
    p: Parsing,
    b: *std.Io.Writer,
) (std.Io.Writer.Error || error{Incomplete})!void {
    if (p.person != .unknown) {
        try b.writeByte('-');
    }
    try append_person(p, b);
    switch (p.case) {
        .nominative => try b.writeByte('N'),
        .accusative => try b.writeByte('A'),
        .genitive => try b.writeByte('G'),
        .dative => try b.writeByte('D'),
        .vocative => try b.writeByte('V'),
        else => return,
    }
    switch (p.number) {
        .singular => try b.writeByte('S'),
        .plural => try b.writeByte('P'),
        else => return,
    }
    switch (p.gender) {
        .masculine => try b.writeByte('M'),
        .feminine => try b.writeByte('F'),
        .neuter => try b.writeByte('N'),
        .masculine_feminine => try b.writeByte('C'),
        .masculine_neuter => try b.writeByte('C'),
        .masculine_feminine_neuter => try b.writeByte('C'),
        .unknown => try b.writeByte('U'),
    }
}

inline fn append_vp(p: Parsing, b: *std.Io.Writer) !void {
    switch (p.tense_form) {
        .present => try b.writeAll("-P"),
        .imperfect => try b.writeAll("-I"),
        .future => try b.writeAll("-F"),
        .aorist => try b.writeAll("-A"),
        .perfect => try b.writeAll("-R"),
        .pluperfect => try b.writeAll("-L"),
        .second_aorist => try b.writeAll("-2A"),
        .second_future => try b.writeAll("-2F"),
        .second_perfect => try b.writeAll("-2R"),
        .second_pluperfect => try b.writeAll("-2L"),
        else => return,
    }
    switch (p.voice) {
        .active => try b.writeByte('A'),
        .middle => try b.writeByte('M'),
        .passive => try b.writeByte('P'),
        .middle_or_passive => try b.writeByte('E'),
        .middle_deponent => try b.writeByte('D'),
        .passive_deponent => try b.writeByte('O'),
        .middle_or_passive_deponent => try b.writeByte('N'),
        else => return,
    }
    switch (p.mood) {
        .indicative => try b.writeByte('I'),
        .subjunctive => try b.writeByte('S'),
        .optative => try b.writeByte('O'),
        .imperative => try b.writeByte('M'),
        .infinitive => {
            try b.writeByte('N');
            return;
        },
        .participle => {
            try b.writeByte('P');
            try append_cng(p, b);
            return;
        },
        else => return,
    }

    switch (p.person) {
        .first => try b.writeAll("-1"),
        .second => try b.writeAll("-2"),
        .third => try b.writeAll("-3"),
        else => return,
    }
    switch (p.number) {
        .singular => try b.writeByte('S'),
        .plural => try b.writeByte('P'),
        else => return,
    }
}

const std = @import("std");

const Parsing = @import("parsing.zig").Parsing;
