import Challenge.Definitions.LeanWebPSpec.SPECS_FOR_HUMANS.Security.PrefixCodes

namespace LeanWebPProofs

/-- A WebP file carries its own decoding tables. Every table with two or more symbols that the decoder reads from a file and uses is built from code lengths of at most 15 bits that add up to exactly the space available (the "Kraft condition" in the format's rules), so it is complete and not over-full; an over-full table is never used. This holds for the decoder's table check, for the table builder the decoder runs, and for every table the decoder reads from a file. -/
theorem kraft_condition_of_walk : LeanWebPSpec.kraft_condition_of_walk := sorry

/-- The Kraft condition the decoder checks, counted by code length, equals the textbook form, which adds 2^(15 - length) for every symbol that has a code. So every table with two or more symbols that the decoder reads from a file and uses also fills the code space exactly in the textbook form. -/
theorem kraft_forms_agree : LeanWebPSpec.kraft_forms_agree := sorry

/-- Whenever the decoder reads a symbol with a decoding table, the symbol it gets is one of the symbols that table gives a code, never a number outside the table's range. This holds for the reference symbol reader and for the table reader the decoder runs (`Lookup8.decode`). -/
theorem decodeSymbol_in_alphabet : LeanWebPSpec.decodeSymbol_in_alphabet := sorry

/-- When the decoder looks a code up in a table's sorted list of symbols, it reads a position inside the list, provided its running count is consistent: the symbols still to come fit in the list, and the code is one of those of the current length. Reading a symbol with a table, by the reference reader or by the table reader the decoder runs (`Lookup8.decode`), fails only because the input ran out or because no code matched within 15 bits; there is no other failure, such as an index out of range. -/
theorem canonical_lookup_in_range : LeanWebPSpec.canonical_lookup_in_range := sorry

end LeanWebPProofs
