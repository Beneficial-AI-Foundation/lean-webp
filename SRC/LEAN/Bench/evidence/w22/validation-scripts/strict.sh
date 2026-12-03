#!/bin/sh
set -eu
cd "$(dirname "$0")/both-src"
export LEAN_NUM_THREADS=1
for f in LeanWebP/Decoder/Lookup8.lean LeanWebP/Decoder/Fast/FusedBuilder.lean LeanWebP/Decoder/Fast/LengthReservoir.lean LeanWebP/Decoder/Fast/StreamBuckets.lean LeanWebP/Decoder/Fast/StreamedDescriptors.lean LeanWebP/Decoder/Fast/CodeLengths.lean Tests/DirectTable.lean Tests/StreamedDescriptors.lean; do
  lake env lean -DwarningAsError=true "$f"
  echo "$f passed with warnings treated as errors"
done
lake env lean scripts/axioms.lean > ../evidence/both-axioms.log
