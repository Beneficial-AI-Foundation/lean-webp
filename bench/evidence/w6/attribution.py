"""Count cross-color arithmetic and estimate a photo lookup ceiling from the folded stacks."""
import gzip
import json
import sys
from pathlib import Path


def summarize(folder):
    profiles = json.loads((folder / "profile.json").read_text())
    counts = {}
    for path, profile in profiles.items():
        folded = folder / "stacks" / (Path(path).stem + ".folded")
        data = folded.read_text() if folded.exists() else gzip.decompress(
            folded.with_suffix(".folded.gz").read_bytes()).decode()
        total = signed = word = top_pixel = top_lookup = 0
        for row in data.splitlines():
            stack, weight = row.rsplit(" ", 1)
            weight = int(weight)
            total += weight
            if "Transforms_transformColorInverse" in stack or "Transforms_colorTransformDelta" in stack:
                signed += weight
            if "Fast_CrossColor_inverse" in stack:
                word += weight
            if ("Fast_decodeTopImage" in stack and "Pixels_decodePixels" in stack
                    and "decodeSubImage" not in stack):
                top_pixel += weight
                if "PrefixCode_step" in stack or "PrefixCode_decodeSymbol" in stack:
                    top_lookup += weight
        assert total == profile["samples"]
        counts[path] = dict(samples=total, signed_cross_color=signed, word_cross_color=word,
                            top_pixel_samples=top_pixel, top_lookup_samples=top_lookup)
    photo = counts["bench/corpus/dev-photo.webp"]
    fraction = photo["top_lookup_samples"] / photo["samples"]
    # Only photo exercised the P8 loop in the measured development fixture trace.
    # There is one photo with 1/8 of the official geometric score's log weight.
    ratio = 1 - fraction
    return dict(images=counts, photo_lookup_share=fraction, photo_maximum_speedup=1/ratio,
                mixed_minimum_time_ratio=ratio**(1/8), mixed_maximum_speedup=ratio**(-1/8))


if __name__ == "__main__":
    print(json.dumps(summarize(Path(sys.argv[1])), indent=2, sort_keys=True))
