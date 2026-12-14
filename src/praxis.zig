///! Praxis is a zig library supporting the collection of Biblical Greek
///! and Biblical Hebrew vocabulary. The `Dictionary` reads and writes
///! dictinary data, and supports `lookup`, `search` and `autocomplete`
///! functions.
///!
pub const Dictionary = @import("Dictionary.zig").Dictionary;
pub const SearchIndex = @import("search_index.zig").SearchIndex;
pub const Normaliser = @import("Normaliser.zig");

/// The maximum number of bytes (not unicode characters) a word may contain.
pub const max_word_size = @import("search_index.zig").max_word_size;

/// Contains information about a lexeme and its associated forms
pub const Lexeme = @import("Lexeme.zig");

/// Contains information about an individual form of a lexeme.
pub const Form = @import("Form.zig");

/// A lexeme belongs to a language, and a gloss is provided in a language.
pub const Lang = @import("lang.zig").Lang;

/// Short glosses to explain the meaning of a lexeme or form.
pub const Gloss = @import("Gloss.zig");

/// Collate forms of a lexeme into tables that can be displayed to the user.
/// `init()` or `create()` a `Panel` then use `setLexeme()` to fill the
/// `panel.tables` array.
pub const Panels = @import("Panels.zig");

/// Sort lexemes `std.mem.sort(Lexeme, lexemes, {}, stringLessThan);`
pub const lexemeLessThan = Lexeme.lessThan;

/// Sort lexeme forms `std.mem.sort(Form, forms, {}, formLessThan);`
pub const formLessThan = Form.lessThan;

/// Sort Koine Greek words ignoring case, accents and word ending
/// variations `std.mem.sort([]const u8, words, {}, stringLessThan);`
pub const stringLessThan = @import("sort.zig").lessThan;

/// Convert betacode strings into unicode strings.
pub const Betacode = @import("Betacode.zig");
pub const BetacodeType = @import("Betacode.zig").Type;

const parsing = @import("parsing.zig");

/// Contains word tagging/parsing information.
pub const Parsing = parsing.Parsing;

/// Load a `Parsing` struct with parsing in the Byz format.
pub const Byzantine = @import("Byzantine.zig");

/// Load a `Parsing` struct with parsing in the CCAT format.
pub const CCAT = @import("CCAT.zig");

/// Load a `Parsing` struct with parsing in the CNTR format.
pub const CNTR = @import("CNTR.zig");

/// Load a `Parsing` struct with parsing in the CCAT format.
pub const MorphGNT = @import("MorphGNT.zig");

/// The `Module` enum represnts names of common modules.
pub const Module = @import("module.zig").Module;

/// The `Book` enum describes names of all commonly used books.
pub const Book = @import("book.zig").Book;

/// A reference is a book, chapter, verse tag into a paragraph of a `Book`.
pub const Reference = @import("Reference.zig");

/// Parse a string reprentation of a reference into a `Reference` struct,
/// i.e. `parse_reference("Matt 3:4")` or `parse_reference("Mk 3.4")`.
pub const parse_reference = Reference.parse;

/// Convert a Greek word into a standardised roman character version of
/// the Greek word.
pub const transliterateSyllables = @import("transliterate.zig").transliterateSyllables;
pub const transliterateWord = @import("transliterate.zig").transliterateWord;
pub const transliterateChar = @import("transliterate.zig").transliterateChar;

/// Split a sequence of unicode Greek characters into syllables.
/// Characters can be accented. Characters can be composed as NFD or NFC.
pub const syllables = @import("Syllables.zig").syllables;

pub const characterInfo = @import("CharacterInfo.zig").characterInfo;

/// Returns number of unicode characters, accounting for
/// decomposed accents appearing as seperate utf8 entries.
pub const unicodeLength = @import("CharacterInfo.zig").unicodeLength;

pub const extend = @import("LexemeExtender.zig").extend;

pub const random = @import("random.zig");

/// Deprecated. Was used to share a standard way to read a sequence of
/// ascii or unicode characters from a string. Will be removed in the future.
pub const Parser = @import("Parser.zig");

/// A slightly faster hash for HashMaps that contain strings.
pub const FarmHashContext = @import("farmhash64.zig").FarmHashContext;

/// Hash a string into a 64 bit u64 value.
pub const farmhash64 = @import("farmhash64.zig").farmhash64;

/// Return a placeholder dictionary for testing.
pub const test_dictionary = @import("Dictionary.zig").test_dictionary;

/// A simple object pool designed to hold large lists of Forms or Lexemes
pub const Pool = @import("Pool.zig").Pool;

test {
    @import("std").testing.refAllDecls(@This());
}
