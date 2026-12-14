import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Correctness.CodeTables

namespace LeanWebPProofs

/-- For every code length, the list of symbols the decoder collects for that length is exactly as long as the number of symbols the format's rules count for it. -/
theorem symbols_match_count : LeanWebPSpec.symbols_match_count := sorry

/-- Two ways the decoder counts the symbols that have a code give the same number: adding up its tally for each code length gives the length of its sorted list of symbols. -/
theorem tally_matches_order : LeanWebPSpec.tally_matches_order := sorry

/-- A decoding table with only one symbol gives that symbol without reading anything from the file. -/
theorem single_consumes_nothing : LeanWebPSpec.single_consumes_nothing := sorry

end LeanWebPProofs
