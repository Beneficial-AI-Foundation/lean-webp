import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Security.PrefixCodes

namespace LeanWebPProofs

/-- A WebP file carries its own decoding tables. When the decoder's check of such a table reports no unused space, the table's code lengths add up to exactly the space available (the "Kraft condition" in the format's rules), so the table is complete and not over-full. -/
theorem kraft_condition_of_walk : LeanWebPSpec.kraft_condition_of_walk := sorry

/-- Whenever the decoder reads a symbol with a decoding table, the symbol it gets is one of that table's own symbols, never a number outside the table's range. -/
theorem decodeSymbol_in_alphabet : LeanWebPSpec.decodeSymbol_in_alphabet := sorry

/-- When the decoder looks a code up in a table's sorted list of symbols, it reads a position inside the list, provided its running count is consistent: the symbols still to come fit in the list, and the code is one of those of the current length. -/
theorem canonical_lookup_in_range : LeanWebPSpec.canonical_lookup_in_range := sorry

end LeanWebPProofs
