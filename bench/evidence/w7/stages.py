"""Reattribute the published folded stacks, including W7's prepared-selector frames."""
import importlib.util
import json
import sys
from pathlib import Path

spec = importlib.util.spec_from_file_location("w4_stages", "bench/evidence/w4/stages.py")
w4 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(w4)
prior_frame = w4.stage_with_lookup


def stage_with_multi_lookup(stack):
    for frame in reversed(stack.split(";")):
        if "MultiLookup_prepare" in frame:
            return "lookup table setup"
        if "MultiLookup_loop" in frame or "MultiLookup_PreparedSelector_select" in frame:
            return "other pixel loop"
        stage = prior_frame(frame)
        if stage != "other":
            return stage
    return "other"


if __name__ == "__main__":
    w4.stage_with_lookup = stage_with_multi_lookup
    print(json.dumps(w4.analyze(Path(sys.argv[1])), indent=2, sort_keys=True))
