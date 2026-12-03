"""Assign one pipeline stage per sample; record nested ceilings as separate queries."""
from collections import Counter, defaultdict
import gzip
import json
import math
from pathlib import Path
from statistics import fmean
import sys


def classify(stack):
    def has(*labels):
        return any(label in stack for label in labels)
    if has('Lookup8_prepare', 'Lookup8_build', 'LookupPixels_prepare', 'MultiLookup_prepareWith',
           'CachedLookup_weight', 'CachedLookup_choosePlan'):
        return 'table setup'
    if has('Fast_readGroupCodes', 'CodeLengths_read', 'LengthReservoir_', 'CodeLengths_ordered', 'PrefixCode_build', 'FusedBuilder_build'):
        return 'prefix setup'
    if has('Transforms_apply', 'Fast_Transforms', 'PaletteIndex_expand'):
        return 'inverse transforms'
    if has('copyRun', 'insertRun', 'RunSlots_', 'WordCopy_'):
        return 'LZ copy and run-cache update'
    if has('PreparedSelector_select', 'CodeSelector_codesFor', 'Pixels_selectGroup'):
        return 'group selection'
    if has('WideSymbol_', 'LiteralBurst_resumeAt', 'PrefixCode_step', 'decodeSymbol', 'Lookup8_decode', 'readBit', 'Lz77_prefixValue',
           'Lookup8_key', 'Lookup8_advance', 'Lookup8_entry'):
        return 'symbol and bit operations'
    if has('ColorCache', 'hashKey'):
        return 'cache operations'
    if has('GreenPixels_loop', 'SubimageWord_loop', 'decodePixels', 'MultiLookup_loop', 'LookupPixels_loop', 'PreparedKernel_go', 'LiteralBurst_loop','LiteralBurst_span'):
        return 'pixel loop remainder'
    return 'other'


def analyze(folder):
    manifest = json.loads(Path('bench/manifest.json').read_text())['images']
    samples = json.loads((folder/'profile.json').read_text())
    images = {}
    residuals = defaultdict(lambda: defaultdict(list))
    shares = defaultdict(lambda: defaultdict(list))
    for item in manifest:
        file = item['file']
        if file not in samples:
            continue
        name = Path(file).stem
        path = folder/'stacks'/(name+'.folded')
        raw = path.read_text() if path.exists() else gzip.decompress(path.with_suffix('.folded.gz').read_bytes()).decode()
        total = samples[file]['samples']
        stages, prepared = Counter(), Counter()
        targeted = Counter()
        for row in raw.splitlines():
            stack, weight = row.rsplit(' ',1)
            n = int(weight)
            stage = classify(stack)
            stages[stage] += n
            if 'PreparedKernel_go' in stack or 'MultiLookup_loop' in stack:
                prepared[stage] += n
                targeted['whole_prepared_loop'] += n
                if 'Lookup8_decode' in stack or 'MultiLookup_PreparedSelector_select' in stack:
                    targeted['prepared_lookup_or_select_frames'] += n
                if 'PrefixCode_step' in stack or 'PrefixCode_decodeSymbol' in stack:
                    targeted['prepared_original_symbol'] += n
            if 'CodeLengths_readSimple' in stack:
                targeted['simple_prefix_headers'] += n
            builder = 'Fast_PrefixCode_build' in stack or 'Fast_FusedBuilder_build' in stack
            if any(label in stack for label in ('CodeLengths_read','LengthReservoir_','CodeLengths_ordered')) and not builder:
                targeted['prefix_description_excluding_builder'] += n
            if ('LookupPixels_loop' in stack or 'LiteralBurst_loop' in stack) and 'Lookup8_decode' in stack:
                targeted['single_group_lookup'] += n
            if 'LookupPixels_loop' in stack or 'LiteralBurst_loop' in stack or 'LiteralBurst_span' in stack:
                targeted['single_group_loop'] += n
            if 'LiteralBurst_loop' in stack and 'LiteralBurst_span' not in stack:
                targeted['burst_outside_span'] += n
                if 'PrefixCode_step' in stack or 'BitReader_readBit' in stack:
                    targeted['burst_fallback_canonical_or_bit'] += n
            if 'LiteralBurst_span' in stack:
                targeted['machine_literal_span'] += n
            if 'LiteralBurst_loop' in stack and 'Lookup8_decode' in stack:
                targeted['burst_scalar_decode'] += n
            old_pred = 'Transforms_predictorLoop' in stack
            old_color = 'Transforms_crossLoop' in stack or 'Transforms_crossColorLoop' in stack
            fused = 'Transforms_fusedLoop' in stack or 'Transforms_colorPredict' in stack
            plain = 'Transforms_spansLoop' in stack or 'Transforms_predictorSpans' in stack
            if old_color: targeted['standalone_cross_color_loop'] += n
            if fused: targeted['fused_reconstruction'] += n
            if plain and not fused: targeted['plain_predictor_spans'] += n
            if 'Transforms_wordSweep' in stack: targeted['native_span_worker'] += n
            if old_pred or old_color or fused or plain: targeted['reconstruction_family'] += n
            if 'copyRun' in stack: targeted['copy_run'] += n
            if 'WordCopy_' in stack: targeted['machine_copy'] += n
            if 'copyRun' in stack or 'WordCopy_' in stack: targeted['all_pixel_copy'] += n
            if 'WordCopy_fill' in stack: targeted['fill_worker'] += n
            if 'WordCopy_loop' in stack: targeted['general_copy_worker'] += n
            if builder or 'LengthReservoir_' in stack: targeted['normal_builder_or_length_reader'] += n
            if builder:
                targeted['generic_fast_builder'] += n
            if 'Transforms_predictorLoop' in stack:
                targeted['predictor_loop'] += n
            if stage == 'inverse transforms':
                targeted['all_transforms'] += n
        assert stages.total() == total
        images[name] = dict(samples=total, stages=stages, inside_prepared=prepared, inclusive=targeted)
        for key in ('whole_prepared_loop','prepared_lookup_or_select_frames','prepared_original_symbol',
                    'copy_run','machine_copy','all_pixel_copy','fill_worker','general_copy_worker','normal_builder_or_length_reader','simple_prefix_headers','generic_fast_builder','prefix_description_excluding_builder','single_group_loop','single_group_lookup','standalone_cross_color_loop','fused_reconstruction','plain_predictor_spans','native_span_worker','reconstruction_family','machine_literal_span','burst_scalar_decode','burst_outside_span','burst_fallback_canonical_or_bit','predictor_loop','all_transforms'):
            residuals[key][item['workload']].append(math.log1p(-targeted[key]/total))
        for stage in ('table setup','prefix setup','inverse transforms','LZ copy and run-cache update',
                      'group selection','symbol and bit operations','cache operations','pixel loop remainder','other'):
            shares[stage][item['workload']].append(stages[stage]/total)
    return dict(images=images,
                exclusive_mixed_shares={k:fmean(fmean(v) for v in cls.values()) for k,cls in shares.items()},
                inclusive_mixed_ceilings={k:math.exp(-fmean(fmean(v) for v in cls.values()))
                                          for k,cls in residuals.items()})


if __name__=='__main__':
    print(json.dumps(analyze(Path(sys.argv[1])),indent=2,sort_keys=True))
