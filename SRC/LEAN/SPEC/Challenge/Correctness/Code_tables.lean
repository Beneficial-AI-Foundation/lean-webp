import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.CodeTables

namespace LeanWebPProofs

/-- For every code length, the list of symbols the decoder collects for that length is exactly as long as the number of symbols the format's rules count for it. This holds for the reference table builder and for the one-pass scan the decoder runs (`Fast.FusedBuilder.scan`): when the scan accepts the code lengths, its count of unused symbols and the size of each of its per-length lists are the counts the format's rules give. -/
theorem symbols_match_count : LeanWebPSpec.symbols_match_count := sorry

/-- Two ways the decoder counts the symbols that have a code give the same number: adding up its tally for each code length gives the length of its sorted list of symbols. This holds for the reference table builder and for the table finisher the decoder runs (`Fast.FusedBuilder.finish`), whatever per-length lists it is given. -/
theorem tally_matches_order : LeanWebPSpec.tally_matches_order := sorry

/-- A decoding table with only one symbol gives that symbol without reading anything from the file. Every table the decoder builds that has only one symbol is of this one-symbol form: the table builder, the two-symbol "simple" code, and every table the decoder reads from a file give a table that reads bits only when it has at least two symbols. -/
theorem single_consumes_nothing : LeanWebPSpec.single_consumes_nothing := sorry

/-- The decoder accepts every table whose code lengths are at most 15 and fill the code space exactly (the Kraft condition), and builds from them the canonical code the format describes: the count of symbols of each length, and the symbols sorted by code length, then by symbol. -/
theorem complete_codes_accepted : LeanWebPSpec.complete_codes_accepted := sorry

/-- The list of symbols the decoder collects for a code length holds exactly the symbols of that length, in increasing symbol order; the one-pass scan the decoder runs (`Fast.FusedBuilder.scan`) collects the same lists; so does the streamed builder the decoder runs while it reads the code lengths (`Fast.StreamBuckets.run`), with any lengths not yet read counted as 0; and the decoder's full sorted list of symbols is ordered by code length, then by symbol. -/
theorem symbol_lists_are_canonical : LeanWebPSpec.symbol_lists_are_canonical := sorry

/-- Decoding with a table follows the format's canonical code. For a table the decoder builds from code lengths, when the next L bits of the input, read most significant first, are the canonical codeword of a symbol whose code length is L (the first code of that length plus the number of smaller symbols of the same length), the decoder returns that symbol and consumes exactly those L bits. This holds for the reference symbol reader and for the table reader the decoder runs (`Lookup8.decode`). -/
theorem canonical_decoding : LeanWebPSpec.canonical_decoding := sorry

end LeanWebPProofs
