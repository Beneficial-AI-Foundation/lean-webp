/-
Axiom audit. Run by `scripts/check.sh`.

Each named declaration must elaborate and produce an allowlisted axiom report.
The release theorem and both executable entry points are included.

`propext`, `Classical.choice` and `Quot.sound` are the three standard axioms of
Lean's own logic and appear in essentially any development; they are not
project-specific assumptions.
-/
import LeanWebP
open LeanWebP LeanWebP.Proofs

#print axioms LeanWebP.Image.pixels_size
#print axioms LeanWebP.Proofs.image_size
#print axioms LeanWebP.Proofs.decode_output_size
#print axioms LeanWebP.Proofs.decode_pixelCount
#print axioms LeanWebP.Header.checkSize_rejects_oversize
#print axioms LeanWebP.Proofs.decode_rejects_oversize
#print axioms LeanWebP.Proofs.parseHeader_dimensions
#print axioms LeanWebP.Proofs.chunk_in_range
#print axioms LeanWebP.Proofs.decodeSymbol_in_alphabet
#print axioms LeanWebP.Proofs.single_consumes_nothing
#print axioms LeanWebP.Proofs.canonical_lookup_in_range
#print axioms LeanWebP.Proofs.decode_total
#print axioms LeanWebP.hashKey_lt
#print axioms LeanWebP.Lz77.planeCodeToDistance_pos
#print axioms LeanWebP.Spec.RepeatCode.offset_pos
#print axioms LeanWebP.Spec.codeToPlane_size
#print axioms LeanWebP.sumFrom_step
#print axioms LeanWebP.count_le_sumFrom
#print axioms LeanWebP.PrefixCode.weightedSum_step
#print axioms LeanWebP.PrefixCode.weightedSum_done
#print axioms LeanWebP.PrefixCode.kraftWalk_invariant
#print axioms LeanWebP.PrefixCode.countsOf_get
#print axioms LeanWebP.PrefixCode.orderFrom_step
#print axioms LeanWebP.PrefixCode.orderFrom_done
#print axioms LeanWebP.PrefixCode.sumFrom_countsOf_eq
#print axioms LeanWebP.PrefixCode.symbolsFrom_step
#print axioms LeanWebP.PrefixCode.symbolsFrom_done
#print axioms LeanWebP.PrefixCode.symbolsFrom_size
#print axioms LeanWebP.PrefixCode.symbolsOfLength_size
#print axioms LeanWebP.PrefixCode.weightedSum_eq_kraftFrom
#print axioms LeanWebP.PrefixCode.weightedSum_eq_kraft
#print axioms LeanWebP.Spec.countFrom_step
#print axioms LeanWebP.Spec.countFrom_done
#print axioms LeanWebP.Spec.kraftFrom_step
#print axioms LeanWebP.Spec.kraftFrom_done
#print axioms LeanWebP.sumFrom_done
#print axioms LeanWebP.Proofs.tally_matches_order
#print axioms LeanWebP.Proofs.kraftWalk_saturates
#print axioms LeanWebP.Proofs.symbols_match_count
-- The specification link: Spec.kraftFrom <-> what the decoder runs.
#print axioms LeanWebP.Proofs.kraft_condition_of_walk

#print axioms LeanWebP.Fast.PrefixCode.countsOfFrom_get
#print axioms LeanWebP.Fast.PrefixCode.countsOf_get
#print axioms LeanWebP.Fast.PrefixCode.countsOf_eq_ref
#print axioms LeanWebP.Fast.PrefixCode.orderFromCounts_eq_ref
#print axioms LeanWebP.Fast.PrefixCode.canonicalOrder_eq_ref
#print axioms LeanWebP.Fast.FusedBuilder.scan_counts_order
#print axioms LeanWebP.Fast.FusedBuilder.scan_size
#print axioms LeanWebP.Fast.FusedBuilder.build_eq_ref
#print axioms LeanWebP.Fast.PrefixCode.build_eq_ref
#print axioms LeanWebP.Fast.SimpleCode.build_single
#print axioms LeanWebP.Fast.SimpleCode.build_pair
#print axioms LeanWebP.Fast.CodeLengths.readSimple_eq
#print axioms LeanWebP.Fast.CodeLengths.readPrefixCode_eq_ref
#print axioms LeanWebP.Fast.readGroupCodes_eq_ref
#print axioms LeanWebP.Fast.ColorCache.hashKey_eq_ref
#print axioms LeanWebP.Fast.ColorCache.insert_eq_ref
#print axioms LeanWebP.Fast.Pixels.decodePixels_eq_ref
#print axioms LeanWebP.Fast.Pixels.entropyTileIndex_eq
#print axioms LeanWebP.Fast.Pixels.selectGroup_eq
#print axioms LeanWebP.Fast.decodeSubImage_eq_ref
#print axioms LeanWebP.Fast.readGroups_eq_ref
#print axioms LeanWebP.Fast.decodeTopImage_eq_ref
#print axioms LeanWebP.Fast.readTransformList_eq_ref
#print axioms LeanWebP.Fast.CrossColor.signExtendByte_toNat
#print axioms LeanWebP.Fast.CrossColor.channelDelta_mod_byte
#print axioms LeanWebP.Fast.CrossColor.inverse_eq_ref
#print axioms LeanWebP.Fast.PaletteIndex.extractIndex_eq
#print axioms LeanWebP.Fast.PaletteIndex.paletteValue_eq
#print axioms LeanWebP.Fast.PaletteIndex.expand_eq_ref
#print axioms LeanWebP.Fast.Transforms.applyWith_div_eq_ref
#print axioms LeanWebP.Fast.Transforms.apply_eq_ref
#print axioms LeanWebP.Fast.Transforms.applyAll_eq_ref
#print axioms LeanWebP.Fast.decodeStream_eq_ref
#print axioms LeanWebP.Fast.decodeBody_eq_ref
#print axioms LeanWebP.decode_eq_ref
#print axioms LeanWebP.decode
#print axioms LeanWebP.decodeRef

#print axioms LeanWebP.Lookup8.readBit_at
#print axioms LeanWebP.Lookup8.Table.size_eq
#print axioms LeanWebP.Lookup8.prepare
#print axioms LeanWebP.Lookup8.prepare_multi
#print axioms LeanWebP.Lookup8.prepare_single
#print axioms LeanWebP.Lookup8.decode
#print axioms LeanWebP.Lookup8.decode_eq_decodeSymbol
#print axioms LeanWebP.Lookup8.decode_prepared
#print axioms LeanWebP.Fast.LookupPixels.Tables.payloadBytes_le
#print axioms LeanWebP.Fast.LookupPixels.loop_eq_ref
#print axioms LeanWebP.Fast.LookupPixels.decode_eq_ref

#print axioms LeanWebP.Fast.MultiLookup.prepare
#print axioms LeanWebP.Fast.MultiLookup.select_eq_codesFor
#print axioms LeanWebP.Fast.MultiLookup.loop_eq_ref
#print axioms LeanWebP.Fast.MultiLookup.decode
#print axioms LeanWebP.Fast.MultiLookup.decode_eq_ref
#print axioms LeanWebP.Fast.MultiLookup.payloadBudget
#print axioms LeanWebP.Fast.Pixels.insertRun_zero_eq
#print axioms LeanWebP.Fast.Pixels.insertRun_eq_ref
#print axioms LeanWebP.Fast.MultiLookup.selectWith_eq_codesFor
#print axioms LeanWebP.Fast.CachedLookup.payload_eq
#print axioms LeanWebP.Fast.CachedLookup.payload_le
#print axioms LeanWebP.Fast.CachedLookup.decode
#print axioms LeanWebP.Fast.CachedLookup.decode_eq_ref
#print axioms LeanWebP.Fast.CachedLookup.admitted_payload_le
#print axioms LeanWebP.Fast.decodeTopPixels_eq_ref
#print axioms LeanWebP.Lookup8.entry_sound
#print axioms LeanWebP.Lookup8.entry_width
#print axioms LeanWebP.PreparedWord.room
#print axioms LeanWebP.PreparedWord.pairAt
#print axioms LeanWebP.PreparedWord.keyAt_eq
#print axioms LeanWebP.Fast.PreparedKernel.withGroup_eq
#print axioms LeanWebP.Fast.PreparedKernel.run_eq
#print axioms LeanWebP.Fast.PreparedKernel.decodeAbsent_eq_ref
#print axioms LeanWebP.SmallBits.read_eq
#print axioms LeanWebP.Lookup8.lengthKey_sound
#print axioms LeanWebP.Fast.LengthReservoir.readField
#print axioms LeanWebP.Fast.LengthReservoir.wordLoop_eq
#print axioms LeanWebP.Fast.LengthReservoir.readLengths_eq
#print axioms LeanWebP.Fast.CodeLengths.readOrdered_eq_ref
#print axioms LeanWebP.BulkWindow.room
#print axioms LeanWebP.BulkWindow.pairAt
#print axioms LeanWebP.BulkWindow.keyAt_eq
#print axioms LeanWebP.BulkLiteral.channel_sound
#print axioms LeanWebP.BulkLiteral.Hit.sound
#print axioms LeanWebP.BulkLiteral.attempt
#print axioms LeanWebP.Lookup8.entry_of_raw
#print axioms LeanWebP.Lookup8.raw_width
#print axioms LeanWebP.BulkWindow.gatherU_eq
#print axioms LeanWebP.Fast.LiteralBurst.step
#print axioms LeanWebP.Fast.LiteralBurst.Related
#print axioms LeanWebP.Fast.LiteralBurst.span
#print axioms LeanWebP.Fast.LiteralBurst.loop_eq_ref
#print axioms LeanWebP.Fast.LiteralBurst.dispatch_eq_ref
#print axioms LeanWebP.Fast.LiteralBurst.decode_eq_ref
#print axioms LeanWebP.Lookup8.raw_eq
#print axioms LeanWebP.Fast.LiteralBurst.nextIndex
#print axioms LeanWebP.Fast.LiteralBurst.Step.bounded
#print axioms LeanWebP.Fast.LiteralBurst.Next.inWindow
#print axioms LeanWebP.Fast.LiteralBurst.consumed
#print axioms LeanWebP.Fast.LookupPixels.decodeWith_eq_ref
#print axioms LeanWebP.Fast.LiteralBurst.Shape.payloadBytes
#print axioms LeanWebP.Fast.Transforms.predictorSpans_eq
#print axioms LeanWebP.Fast.Transforms.colorPredict_eq
#print axioms LeanWebP.WordCopy.copy_eq
#print axioms LeanWebP.WideSymbol.resolve_eq
#print axioms LeanWebP.WideSymbol.fresh_eq
#print axioms LeanWebP.Fast.LiteralBurst.WideStep.bounded
#print axioms LeanWebP.Fast.LiteralBurst.WideStep.inWindow
#print axioms LeanWebP.Fast.LiteralBurst.WideStep.correct
#print axioms LeanWebP.Fast.LiteralBurst.stepWide
#print axioms LeanWebP.Fast.SubimageWord.loop_eq_ref
#print axioms LeanWebP.Fast.SubimageWord.decode_eq_ref
